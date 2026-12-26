local ShareGameAnalytics = {}
ShareGameAnalytics.__index = ShareGameAnalytics

ShareGameAnalytics.ButtonName = {
	LuaChatInputBar = "luaChatInputBar",
	LuaGameDetails = "luaGameDetails",
}

ShareGameAnalytics.EventName = {
	InviteSent = "inputShareGameInviteSent",
	EntryPoint = "inputShareGameEntryPoint",
}

ShareGameAnalytics.DiagCounters = {
	EntryPoint = {
		[ShareGameAnalytics.ButtonName.LuaChatInputBar] = game:DefineFastString(
			"LuaShareGameLuaChatInputBarEntryCounter",
			"LuaShareGameLuaChatInputBarEntryCounter"
		),
		[ShareGameAnalytics.ButtonName.LuaGameDetails] = game:DefineFastString(
			"LuaShareGameLuaGameDetailsEntryCounter",
			"LuaShareGameLuaGameDetailsEntryCounter"
		),
	},

	InviteSent = {
		[ShareGameAnalytics.ButtonName.LuaChatInputBar] = game:DefineFastString(
			"LuaShareGameLuaChatInputBarInviteCounter",
			"LuaShareGameLuaChatInputBarInviteCounter"
		),
		[ShareGameAnalytics.ButtonName.LuaGameDetails] = game:DefineFastString(
			"LuaShareGameLuaGameDetailsInviteCounter",
			"LuaShareGameLuaGameDetailsInviteCounter"
		),
	},
}

function ShareGameAnalytics.new(eventStreamImpl, diagImpl, buttonName)
	assert(eventStreamImpl, "EventStream implementation not found.")
	assert(diagImpl, "Diag implementation not found.")
	assert(buttonName, "ButtonName not found.")

	return setmetatable({
		_eventStreamImpl = eventStreamImpl,
		_diagImpl = diagImpl,
		_buttonName = buttonName,
	}, ShareGameAnalytics)
end

function ShareGameAnalytics:onActivatedInviteSent(placeId, gameId, senderId, conversationId, list)
	local buttonName = self:_getButtonName()

	local inviteSent = ShareGameAnalytics.EventName.InviteSent
	local participants = table.concat(list, ",")
	local v = {
		btn = buttonName,
		placeId = tostring(placeId),
		gameId = tostring(gameId),
		senderId = senderId,
		conversationId = tostring(conversationId),
		participants = participants,
	}
	self:_getEventStream():setRBXEventStream("touch", inviteSent, v)

	local entry = ShareGameAnalytics.DiagCounters.InviteSent[self:_getButtonName()]
	if entry then
		self:_getDiag():reportCounter(entry, 1)
	end
end

function ShareGameAnalytics:inputShareGameEntryPoint(input, p)
	local buttonName = self:_getButtonName()

	local entryPoint = ShareGameAnalytics.EventName.EntryPoint
	local v = {
		btn = buttonName,
		placeId = input and tostring(input),
		gameId = p and tostring(p),
	}

	self:_getEventStream():setRBXEventStream("touch", entryPoint, v)

	local entry = ShareGameAnalytics.DiagCounters.EntryPoint[self:_getButtonName()]
	if entry then
		self:_getDiag():reportCounter(entry, 1)
	end
end

function ShareGameAnalytics:_getEventStream()
	return self._eventStreamImpl
end

function ShareGameAnalytics:_getDiag()
	return self._diagImpl
end

function ShareGameAnalytics:_getButtonName()
	return self._buttonName
end

return ShareGameAnalytics