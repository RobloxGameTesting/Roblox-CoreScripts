local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local DiagEventTypes = SocialLuaAnalytics.Analytics.Enums.DiagEventTypes

local EventNames = require(script.Parent.EventNames)

local defineFastStrings = {
	Done = game:DefineFastString("UserSearchLoadingTimeDoneStats", "UserSearchLoadingTimeDone"),
	Failed = game:DefineFastString("UserSearchLoadingTimeFailedStats", "UserSearchLoadingTimeFailed"),
}

local defineFastStrings2 = {
	Done = game:DefineFastString("UserSearchLoadingTimeNextPageDoneStats", "UserSearchLoadingTimeNextPageDone"),
	Failed = game:DefineFastString("UserSearchLoadingTimeNextPageFailedStats", "UserSearchLoadingTimeNextPageFailed"),
}

local byStatus = {
	Done = "UserSearchLoadedDone",
	Failed = "UserSearchLoadedFailed",
}

local byStatus2 = {
	Done = "UserSearchLoadedNextPageDone",
	Failed = "UserSearchLoadedNextPageFailed",
}

return {
	[EventNames.PlayerFriendRequest] = {
		type = DiagEventTypes.Counter,
		name = game:DefineFastString("UserSearchPlayerFriendRequestCounter", "UserSearchPlayerFriendRequest"),
	},
	[EventNames.PlayerFriendAccept] = {
		type = DiagEventTypes.Counter,
		name = game:DefineFastString("UserSearchPlayerFriendAcceptCounter", "UserSearchPlayerFriendAccept"),
	},
	[EventNames.PlayerTileClick] = {
		type = DiagEventTypes.Counter,
		name = game:DefineFastString("UserSearchPlayerTileClickCounter", "UserSearchPlayerTileClick"),
	},
	[EventNames.PlayerTileImpressions] = {
		type = DiagEventTypes.Counter,
		name = game:DefineFastString("UserSearchPlayerTileImpressionsCounter", "UserSearchPlayerTileImpressions"),
		count = function(p)
			return if p and p.playerId then #p.playerId else 0
		end,
	},
	[EventNames.UserSearchLoadingTime] = {
		type = DiagEventTypes.Stats,
		name = function(p)
			if p.nextPage then
				return defineFastStrings2[p.status]
			end
			return defineFastStrings[p.status]
		end,
		stats = function(p)
			return p.loadingTime or 0
		end,
	},
	[EventNames.UserSearchLoaded] = {
		type = DiagEventTypes.Counter,
		name = function(p)
			if p.nextPage then
				return byStatus2[p.status]
			end
			return byStatus[p.status]
		end,
		platformSpecificity = SocialLuaAnalytics.Analytics.Enums.PlatformSpecificity.BucketsOnly,
	},
}