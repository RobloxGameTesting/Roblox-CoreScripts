local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local TimeToInteractiveTracker = require(parent.TimeToInteractiveTracker).TimeToInteractiveTracker

local eventName = {
	MobileCardMounted = "MobileGameJoinCardOpened_Mounted",
	MobileBannerMounted = "MobileGameJoinCardOpened_BannerLoaded",
	PeopleListMounted = "PeopleListContextualMenuOpen_Mounted",
}

local surface = {
	MobileGameJoinCard = "mobile_game_join_card",
	PeopleListContextualMenu = "people_list_contextual_menu",
}

local GameJoinCardTTI = {}

GameJoinCardTTI.EventName = eventName
GameJoinCardTTI.Surface = surface

local v

function GameJoinCardTTI.trackMobileCardClickStart()
	v = tick() * 1000

	TimeToInteractiveTracker.trackStart(eventName.MobileCardMounted, true)
	TimeToInteractiveTracker.updateMetadata(eventName.MobileCardMounted, {
		category = "social_game_join_card",
		page = surface.MobileGameJoinCard,
	})

	TimeToInteractiveTracker.trackStart(eventName.MobileBannerMounted, true)
	TimeToInteractiveTracker.updateMetadata(eventName.MobileBannerMounted, {
		category = "social_game_join_card",
		page = surface.MobileGameJoinCard,
	})
end

function GameJoinCardTTI.consumeMobileCardClickStartMs()
	local v2 = v
	v = nil
	return v2
end

function GameJoinCardTTI.trackCardMounted()
	TimeToInteractiveTracker.trackEnd(eventName.MobileCardMounted)
end

function GameJoinCardTTI.trackBannerLoaded()
	TimeToInteractiveTracker.trackEnd(eventName.MobileBannerMounted)
end

function GameJoinCardTTI.trackPeopleListClickStart()
	TimeToInteractiveTracker.trackStart(eventName.PeopleListMounted, true)
	TimeToInteractiveTracker.updateMetadata(eventName.PeopleListMounted, {
		category = "social_game_join_card",
		page = surface.PeopleListContextualMenu,
	})
end

function GameJoinCardTTI.trackPeopleListMounted()
	TimeToInteractiveTracker.trackEnd(eventName.PeopleListMounted)
end

return GameJoinCardTTI