local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")

local parent = DiscoveryAnalytics.Parent
local LoggingProtocol = require(parent.LoggingProtocol)

local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger
local t = require(parent.t)
local getVideoEventParamsValidator = require(script.Parent.getVideoEventParamsValidator)
local VideoEventInterfaceKey = require(script.Parent.VideoEventInterfaceKey)

local throttlingPercentage = game:DefineFastInt("DiscoveryVideoPlayEventHundredthsPercent", 0)
local FFlagLuaAppEnableNxMRoduxApportioning = require(parent.SharedFlags).FFlagLuaAppEnableNxMRoduxApportioning
local FFlagLuaAppDiscoveryMomentVideoTelemetry = require(parent.SharedFlags).FFlagLuaAppDiscoveryMomentVideoTelemetry

local strictInterface = t.strictInterface({
	videoAssetId = t.string,
	videoPlaybackSessionId = t.string,
	universeId = t.string,
	rootPlaceId = t.string,
	gameSetTypeId = t.optional(t.string),
	sortPos = t.optional(t.number),
	nativeAdData = t.optional(t.string),
	tileType = t.optional(t.string),
	contentType = t.optional(t.string),
	isMoment = if FFlagLuaAppDiscoveryMomentVideoTelemetry then t.optional(t.boolean) else nil,
})

local strictInterface2
if FFlagLuaAppEnableNxMRoduxApportioning then
	strictInterface2 = t.strictInterface({
		videoAssetId = t.string,
		videoPlaybackSessionId = t.string,
		gameSetTypeId = t.optional(t.string),
		sortPos = t.optional(t.number),
		nativeAdData = t.string,
		tileType = t.string,
		contentType = t.optional(t.string),
	})
end

local strictInterface3
if FFlagLuaAppEnableNxMRoduxApportioning then
	strictInterface3 = t.strictInterface({
		videoAssetId = t.string,
		videoPlaybackSessionId = t.string,
		universeId = t.string,
		rootPlaceId = t.string,
		gameSetTypeId = t.optional(t.string),
		sortPos = t.optional(t.number),
		nativeAdData = t.string,
		tileType = t.string,
		contentType = t.optional(t.string),
	})
end

local strictInterfaces = {
	[VideoEventInterfaceKey.DefaultGameTile] = strictInterface,
	[VideoEventInterfaceKey.OneByTwoTileAdLink] =
		if FFlagLuaAppEnableNxMRoduxApportioning then strictInterface2 else nil,

	[VideoEventInterfaceKey.OneByTwoTileGame] = if FFlagLuaAppEnableNxMRoduxApportioning then strictInterface3 else nil,
}

local v = {
	eventName = "discoveryVideoPlay",
	backends = {
		LoggingProtocol.TelemetryBackends.Points,
		LoggingProtocol.TelemetryBackends.EventIngest,
	},
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 25, 4, 23 },
	description = "Fire when discovery video playback session starts",
	links = "",
}

local function discoveryVideoPlayEvent(p, p2)
	local videoEventParamsValidator = getVideoEventParamsValidator(p2)
	local strictInterface = strictInterfaces[videoEventParamsValidator]
	if strictInterface == nil then
		DiscoveryEventErrorLogger.reportError(
			"DiscoveryVideoPlayEventMissingInterface",
			"No validator registered for video event interface key",
			{ interfaceKey = videoEventParamsValidator }
		)
	else
		local success, result = strictInterface(p2)
		if not success then
			DiscoveryEventErrorLogger.reportError("DiscoveryVideoPlayEventInvalidInterface", result)
		end
	end

	local default = LoggingProtocol.default
	default:logRobloxTelemetryEvent(v, {
		Enum.TelemetryStandardizedField.AddSessionInfo,
		Enum.TelemetryStandardizedField.AddOsInfo,
	}, p2, p)
end

return discoveryVideoPlayEvent