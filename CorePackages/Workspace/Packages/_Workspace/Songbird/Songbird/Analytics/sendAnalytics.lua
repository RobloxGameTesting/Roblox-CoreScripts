local Songbird = script:FindFirstAncestor("Songbird")

local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local Cryo = require(Songbird.Parent.Cryo)
local LoggingProtocol = require(Songbird.Parent.LoggingProtocol)

local types = require(Songbird.types)

local getFIntSongbirdTelemetryThrottle = require(Songbird.Flags.getFIntSongbirdTelemetryThrottle)

local default = LoggingProtocol.default

local v = {
	eventName = "NowPlayingPeekAnalytics",
	backends = { LoggingProtocol.TelemetryBackends.EventIngest },
	throttlingPercentage = getFIntSongbirdTelemetryThrottle(),

	lastUpdated = { 24, 30, 9 },
	description = " Peek UI related analytics ",
	links = "https://roblox.atlassian.net/l/cp/VLpzDBz5",
}

local function sendAnalytics(p)
	local v2 = {
		placeid = tostring(game.PlaceId),
		sessionid = RbxAnalyticsService:GetSessionId(),
		universeid = tostring(game.GameId),
	}

	local joined = Cryo.Dictionary.join(p, v2)

	default:logRobloxTelemetryEvent(v, nil, joined)

	return nil
end

return sendAnalytics