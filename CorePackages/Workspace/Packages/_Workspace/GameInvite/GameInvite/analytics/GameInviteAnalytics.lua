local GameInvite = script:FindFirstAncestor("GameInvite")

local parent = GameInvite.Parent

local Cryo = require(parent.Cryo)

game:DefineFastFlag("GameInviteModalIncludeLinkIdInShareButton", false)

local GameInviteAnalytics = {}
GameInviteAnalytics.__index = GameInviteAnalytics

GameInviteAnalytics.ButtonName = {
	SettingsHub = "settingsHub",
	ModalPrompt = "modalPrompt",
	GameDetailsMoreMenu = "uaGameDetailsMoreMenu",
	GameDetailsPlayWithFriendsMenu = "uaGameDetailsPlayWithFriendsMenu",
}

GameInviteAnalytics.EventName = {
	InviteSent = "inputShareGameInviteSent",
	EntryPoint = "inputShareGameEntryPoint",
	LinkGenerated = "linkGenerated",
	ShareButtonClick = "buttonClick",
	InviteSearchFocused = "inviteSearchFocused",
	GameInviteModal = "gameInviteModal",
}

GameInviteAnalytics.ActionType = {
	ModalOpen = "modalOpen",
	InviteTriggered = "inviteTriggered",
	ModalClose = "modalClose",
	InviteFailure = "inviteFailure",
}

GameInviteAnalytics.DiagCounters = {
	EntryPoint = {
		[GameInviteAnalytics.ButtonName.SettingsHub] = settings():GetFVariable("LuaShareGameSettingsHubEntryCounter"),
		[GameInviteAnalytics.ButtonName.ModalPrompt] = settings():GetFVariable("LuaShareGameModalPromptEntryCounter"),
	},

	InviteSent = {
		[GameInviteAnalytics.ButtonName.SettingsHub] = settings():GetFVariable("LuaShareGameSettingsHubInviteCounter"),
		[GameInviteAnalytics.ButtonName.ModalPrompt] = settings():GetFVariable("LuaShareGameModalPromptInviteCounter"),
	},
}

function GameInviteAnalytics.new()
	local self = {
		_eventStreamImpl = nil,
		_diagImpl = nil,
		_buttonName = nil,
	}
	setmetatable(self, GameInviteAnalytics)

	return self
end

function GameInviteAnalytics:withEventStream(eventStreamImpl)
	self._eventStreamImpl = eventStreamImpl
	return self
end

function GameInviteAnalytics:withDiag(diagImpl)
	self._diagImpl = diagImpl
	return self
end

function GameInviteAnalytics:withButtonName(buttonName)
	self._buttonName = buttonName
	return self
end

function GameInviteAnalytics:onActivatedInviteSent(_, conversationId, list, p, p2)
	local buttonName = self:_getButtonName()
	local text = "inGame"
	if self:_getIsUniversalApp() then
		text = "inApp"
	end
	local inviteSent = GameInviteAnalytics.EventName.InviteSent
	local participants = table.concat(list, ",")
	local placeId, gameId

	if self:_getIsUniversalApp() then
		placeId = tostring(p)
		gameId = tostring(p2)
	else
		placeId = tostring(game.PlaceId)
		gameId = tostring(game.GameId)
	end
	local v = {
		btn = buttonName,
		placeId = placeId,
		gameId = gameId,
		conversationId = tostring(conversationId),
		participants = participants,
	}
	self:_getEventStream():setRBXEventStream(text, inviteSent, v)

	local entry = GameInviteAnalytics.DiagCounters.InviteSent[self:_getButtonName()]
	if entry then
		self:_getDiag():reportCounter(entry, 1)
	end
end

function GameInviteAnalytics:inputShareGameEntryPoint(input, p)
	local buttonName = self:_getButtonName()
	local text = "inGame"
	if self:_getIsUniversalApp() then
		text = "inApp"
	end
	local entryPoint = GameInviteAnalytics.EventName.EntryPoint
	local placeId, gameId

	if self:_getIsUniversalApp() then
		placeId = tostring(input)
		gameId = tostring(p)
	else
		placeId = tostring(game.PlaceId)
		gameId = tostring(game.GameId)
	end
	local v = {
		btn = buttonName,
		placeId = placeId,
		gameId = gameId,
	}
	self:_getEventStream():setRBXEventStream(text, entryPoint, v)

	local entry = GameInviteAnalytics.DiagCounters.EntryPoint[self:_getButtonName()]
	if entry then
		self:_getDiag():reportCounter(entry, 1)
	end
end

function GameInviteAnalytics:linkGenerated(p)
	local linkGenerated = GameInviteAnalytics.EventName.LinkGenerated

	local v = {
		linkType = p.linkType,
		linkId = p.linkId,
		page = "inGameMenu",
		subpage = "inviteFriendsPage",
	}
	self:_getEventStream():setRBXEventStream("shareLinks", linkGenerated, v)
end

function GameInviteAnalytics:onShareButtonClick(p: number?)
	local shareButtonClick = GameInviteAnalytics.EventName.ShareButtonClick

	local v = {
		btn = "shareServerInviteLink",
		page = "inGameMenu",
		subpage = "inviteFriendsPage",
		linkId = if game:GetFastFlag("GameInviteModalIncludeLinkIdInShareButton") then p else nil,
		isShortUrlEnabled = true,
	}
	self:_getEventStream():setRBXEventStream("shareLinks", shareButtonClick, v)
end

function GameInviteAnalytics:onSearchFocused()
	local inviteSearchFocused = GameInviteAnalytics.EventName.InviteSearchFocused
	local text = "inGame"
	local state = {
		btn = self:_getButtonName(),
		page = "inGameMenu",
		subpage = "inviteFriendsPage",
	}
	if self:_getIsUniversalApp() then
		text = "inApp"
		state.page = "inAppGameDetails"
	end
	self:_getEventStream():setRBXEventStream(text, inviteSearchFocused, state)
end

function GameInviteAnalytics:sendEvent(p, p2, p3)
	local joined = Cryo.Dictionary.join(p2.Args, {
		placeId = if self:_getIsUniversalApp() and p3 and p3.place_id then p3.place_id else game.PlaceId,
	})
	if p3 then
		joined = Cryo.Dictionary.join(joined, p3)
	end
	self:_getEventStream():setRBXEventStream(p, p2.Type, joined)
end

function GameInviteAnalytics:sendGameInviteModalEvent(p, p2)
	local v = {
		place_id = if self:_getIsUniversalApp() and p2 and p2.place_id then p2.place_id else game.PlaceId,
	}
	if p2 then
		v = Cryo.Dictionary.join(v, p2)
	end
	self:_getEventStream():setRBXEventStream(p, GameInviteAnalytics.EventName.GameInviteModal, v)
end

function GameInviteAnalytics:_getEventStream()
	assert(self._eventStreamImpl, "EventStream implementation not found. Did you forget to construct withEventStream?")
	return self._eventStreamImpl
end

function GameInviteAnalytics:_getDiag()
	assert(self._diagImpl, "Diag implementation not found. Did you forget to construct withDiag?")
	return self._diagImpl
end

function GameInviteAnalytics:_getButtonName()
	assert(self._buttonName, "ButtonName not found. Did you forget to construct withButtonName?")
	return self._buttonName
end

function GameInviteAnalytics:_getIsUniversalApp(): boolean
	assert(self._buttonName, "ButtonName not found. Did you forget to construct withButtonName?")
	return self._buttonName == GameInviteAnalytics.ButtonName.GameDetailsMoreMenu
		or self._buttonName == GameInviteAnalytics.ButtonName.GameDetailsPlayWithFriendsMenu
end

return GameInviteAnalytics