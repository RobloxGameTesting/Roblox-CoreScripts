local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpService = game:GetService("HttpService")

local FFlagPresenceRefetchTelemetryRequestId = require(parent.SharedFlags.FFlagPresenceRefetchTelemetryRequestId)

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local LoggingProtocol = require(parent.LoggingProtocol)

local SupportedTelemetryBackends = SocialLuaAnalytics.Analytics.Enums.SupportedTelemetryBackends

local emitter = SocialLuaAnalytics.Telemetry.createEmitter({
	telemetryImpl = LoggingProtocol.default,
	defaultTelemetryConfig = {
		throttlingThousandths = game:DefineFastInt("FriendsCommonAnalyticsThrottlingThousandths", 10000),
		links = "https://docs.google.com/document/d/1uRCdl8pEuiW9wDiOTL39JPMGLhgxtpvVgiXovE8Xof4",
	},
	getSharedInfo = function()
		return {}
	end,
})

local telemetry = SocialLuaAnalytics.Telemetry.new({
	name = "FriendsSortFeFindFriendsResponse",
	description = "User making a request to /FindFriends",
	lastUpdated = { 2026, 6, 18 },
	backendsList = {
		{
			type = SupportedTelemetryBackends.EventIngest,
			format = function(value, _)
				return value
			end,
		},
	},
})

local telemetry2 = SocialLuaAnalytics.Telemetry.new({
	name = "FriendsSortFeGetAllOnlineFriendsResponse",
	description = "User making a request to /GetAllOnlineFriends",
	lastUpdated = { 2026, 6, 18 },
	backendsList = {
		{
			type = SupportedTelemetryBackends.EventIngest,
			format = function(value, _)
				return value
			end,
		},
	},
})

local function generateRequestId(flag: boolean?): string
	if FFlagPresenceRefetchTelemetryRequestId and flag then
		return string.format("friends-sort-refetch-%s", HttpService:GenerateGUID(false))
	end

	return string.format("friends-sort-%s", HttpService:GenerateGUID(false))
end

local function getRequestOptions(friendssort: string?)
	if friendssort == nil then
		return nil
	end

	return {
		headers = { ["friends-sort"] = friendssort },
	}
end

local function safeEmit(telemetry, p) -- 2 equivalent calls inferred from this helper
	pcall(function()
		emitter.emit(telemetry, p)
	end)
end

local function emitFindFriendsResponse(requestId: string, list)
	safeEmit(telemetry, { -- inferred equivalent call
		requestId = requestId,
		friendIds = table.concat(list, ","),
		sortType = "FriendScore",
	})
end

local function emitGetAllOnlineFriendsResponse(requestId: string, list)
	safeEmit(telemetry2, { -- inferred equivalent call
		requestId = requestId,
		friendIds = table.concat(list, ","),
		sortType = "Carousel",
	})
end

return {
	generateRequestId = generateRequestId,
	getRequestOptions = getRequestOptions,
	emitFindFriendsResponse = emitFindFriendsResponse,
	emitGetAllOnlineFriendsResponse = emitGetAllOnlineFriendsResponse,
}