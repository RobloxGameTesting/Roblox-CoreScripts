local FriendsCarousel = script:FindFirstAncestor("FriendsCarousel")
local parent = FriendsCarousel.Parent

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local DiagEventTypes = SocialLuaAnalytics.Analytics.Enums.DiagEventTypes

local EventNames = require(script.Parent.EventNames)
local FetchNames = require(script.Parent.FetchNames)

local defineFastStrings = {
	Done = game:DefineFastString("AllFriendsCarouselLoadingTimeDoneStats", "AllFriendsCarouselLoadingTimeDone"),
	Failed = game:DefineFastString("AllFriendsCarouselLoadingTimeFailedStats", "AllFriendsCarouselLoadingTimeFailed"),
}

local defineFastStrings2 = {
	Done = game:DefineFastString(
		"AllFriendsNextPageCarouselLoadingTimeDoneStats",
		"AllFriendsNextPageCarouselLoadingTimeDone"
	),
	Failed = game:DefineFastString(
		"AllFriendsNextPageCarouselLoadingTimeFailedStats",
		"AllFriendsNextPageCarouselLoadingTimeFailed"
	),
}

local defineFastStrings3 = {
	Done = game:DefineFastString("OnlineFriendsCarouselLoadingTimeDoneStats", "OnlineFriendsCarouselLoadingTimeDone"),
	Failed = game:DefineFastString(
		"OnlineFriendsCarouselLoadingTimeFailedStats",
		"OnlineFriendsCarouselLoadingTimeFailed"
	),
}

local defineFastStrings4 = {
	Done = game:DefineFastString("OldAllFriendsCarouselLoadingTimeDoneStats", "OldAllFriendsCarouselLoadingTimeDone"),
	Failed = game:DefineFastString(
		"OldAllFriendsCarouselLoadingTimeFailedStats",
		"OldAllFriendsCarouselLoadingTimeFailed"
	),
}

local defineFastString = game:DefineFastString("FriendsCarouselUILoadingTimeStats", "FriendsCarouselUILoadingTime")

local name = game:DefineFastString(
	"OnlineFriendsRefetchOnPresenceUpdateCounter",
	"OnlineFriendsRefetchOnPresenceUpdate"
)

local name2 = game:DefineFastString(
	"OnlineFriendsRefetchOnFriendshipUpdateCounter",
	"OnlineFriendsRefetchOnFriendshipUpdate"
)

return {
	[EventNames.CarouselLoadedWithUsers] = {
		name = game:DefineFastString("FriendsCarouselLoadedWithUsers", "FriendsCarouselLoadedWithUsers"),
	},
	[EventNames.UserPressed] = {
		name = game:DefineFastString("FriendsCarouselUserPressed", "FriendsCarouselUserPressed"),
	},
	[EventNames.RequestFriendship] = {
		name = game:DefineFastString("FriendsCarouselRequestFriendship", "FriendsCarouselRequestFriendship"),
	},
	[EventNames.RevokeFriendRequest] = {
		name = game:DefineFastString("FriendsCarouselRevokeFriendRequest", "FriendsCarouselRevokeFriendRequest"),
	},
	[EventNames.ViewAllFriends] = {
		name = game:DefineFastString("HomePageNavigationViewAllFriends", "HomePageNavigationFriendsLanding"),
	},
	[EventNames.ViewAddFriends] = {
		name = game:DefineFastString("HomePageNavigationViewAddFriends", "AddFriendsHomeEntry"),
	},
	[EventNames.PaginatedFriendsCarouselLoadingTime] = {
		type = DiagEventTypes.Stats,
		name = function(data)
			if data.fetch == FetchNames.AllFriends then
				if data.nextPage then
					return defineFastStrings2[data.status]
				end
				return defineFastStrings[data.status]
			end
			return defineFastStrings3[data.status]
		end,
		stats = function(p)
			return p.loadingTime or 0
		end,
	},
	[EventNames.FriendsEndpointLoadingTime] = {
		type = DiagEventTypes.Stats,
		name = function(p)
			return defineFastStrings4[p.status]
		end,
		stats = function(p)
			return p.loadingTime or 0
		end,
	},
	[EventNames.FriendsCarouselUILoadingTime] = {
		type = DiagEventTypes.Stats,
		name = function(p): string
			return `{defineFastString}_{p.fetch}`
		end,
		stats = function(p)
			return p.loadingTime or 0
		end,
	},
	[EventNames.OnlineFriendsRefetchOnPresenceUpdate] = {
		type = DiagEventTypes.Counter,
		name = name,
	},
	[EventNames.OnlineFriendsRefetchOnFriendshipUpdate] = {
		type = DiagEventTypes.Counter,
		name = name2,
	},
}