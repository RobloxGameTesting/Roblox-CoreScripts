local TelemetryService = game:GetService("TelemetryService")

local SponsoredTilesTelemetry = script:FindFirstAncestor("SponsoredTilesTelemetry")
local parent = SponsoredTilesTelemetry.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppEnableOneByTwoTileFunnelTelemetry = SharedFlags.FFlagLuaAppEnableOneByTwoTileFunnelTelemetry

local ctaType = {
	GameJoin = "GameJoin",
	Clickout = "Clickout",
}

local standardizedFields = if FFlagLuaAppEnableOneByTwoTileFunnelTelemetry
	then { Enum.TelemetryStandardizedField.AddOsInfo, Enum.TelemetryStandardizedField.AddSessionInfo }
	else nil

local v = if FFlagLuaAppEnableOneByTwoTileFunnelTelemetry then {} else nil

local v2 = {
	eventName = "OneByTwoTileActivated",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 26, 8, 5 },
	description = "Counter for OneByTwoTileActivated events.",
}

local v3 = {
	eventName = "OneByTwoTileCtaActivated",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 26, 8, 5 },
	description = "Counter for OneByTwoTileCtaActivated events.",
}

local v4 = {
	eventName = "OneByTwoTileGameJoinInitiated",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 26, 8, 5 },
	description = "Counter for OneByTwoTileGameJoinInitiated events.",
}

local v5 = {
	eventName = "OneByTwoTileVideoLoaded",
	backends = {
		"EventIngest",
		"Points",
	},
	throttlingPercentage = game:DefineFastInt("LuaAppOneByTwoTileVideoLoadedTelemetryThrottleHundredthsPercent", 0),
	lastUpdated = { 26, 8, 26 },
	description = "Fired when OneByTwoTile VideoDisplay LoadAsync succeeds.",
}

local function makeFunnelConfig(eventName: string, description: string)
	return {
		eventName = eventName,
		backends = {
			"EventIngest",
			"Points",
		},
		throttlingPercentage = 10000,
		lastUpdated = { 26, 9, 21 },
		description = description,
		links = "https://roblox.atlassian.net/browse/ADS-11511",
	}
end

local funnelConfig = if FFlagLuaAppEnableOneByTwoTileFunnelTelemetry
	then makeFunnelConfig(
		"OneByTwoTileResponseReceived",
		"Fired when an omni-recommendations response contains a OneByTwoTile."
	)
	else nil

local funnelConfig2 = if FFlagLuaAppEnableOneByTwoTileFunnelTelemetry
	then makeFunnelConfig("OneByTwoTilePlaced", "Fired when a OneByTwoTile is placed into a grid.")
	else nil

local funnelConfig3 = if FFlagLuaAppEnableOneByTwoTileFunnelTelemetry
	then makeFunnelConfig("OneByTwoTileSkipped", "Fired when a OneByTwoTile cannot be placed into any grid.")
	else nil

local funnelConfig4 = if FFlagLuaAppEnableOneByTwoTileFunnelTelemetry
	then makeFunnelConfig("OneByTwoTileRendered", "Fired when a OneByTwoTile component mounts.")
	else nil

local function logFunnelEvent(funnelConfig, customFields) -- 4 equivalent calls inferred from this helper
	local text = `{funnelConfig.eventName}:{customFields.oneByTwoTileFlowId}`
	if v[text] then
		return
	end
	v[text] = true
	TelemetryService:LogEvent(funnelConfig, {
		standardizedFields = standardizedFields,
		customFields = customFields,
	})
end

local OneByTwoTileTelemetry = { CtaType = ctaType }

function OneByTwoTileTelemetry.logOneByTwoTileActivated()
	TelemetryService:LogCounter(v2, {}, 1)
end

function OneByTwoTileTelemetry.logOneByTwoTileCtaActivated(ctaType: string)
	TelemetryService:LogCounter(v3, { customFields = { CtaType = ctaType } }, 1)
end

function OneByTwoTileTelemetry.logOneByTwoTileGameJoinInitiated()
	TelemetryService:LogCounter(v4, {}, 1)
end

function OneByTwoTileTelemetry.logOneByTwoTileVideoLoaded(
	videoLengthSec: number,
	loadDurationSec: number,
	nativeAdData: string?
)
	TelemetryService:LogEvent(v5, {
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddOsInfo,
			Enum.TelemetryStandardizedField.AddSessionInfo,
		},
		customFields = {
			videoLengthSec = videoLengthSec,
			loadDurationSec = loadDurationSec,
			nativeAdData = nativeAdData,
		},
	})
end

function OneByTwoTileTelemetry.logOneByTwoTileResponseReceived(customFields)
	logFunnelEvent(funnelConfig, customFields) -- inferred equivalent call
end

function OneByTwoTileTelemetry.logOneByTwoTilePlaced(customFields)
	logFunnelEvent(funnelConfig2, customFields) -- inferred equivalent call
end

function OneByTwoTileTelemetry.logOneByTwoTileSkipped(customFields)
	logFunnelEvent(funnelConfig3, customFields) -- inferred equivalent call
end

function OneByTwoTileTelemetry.logOneByTwoTileRendered(customFields)
	logFunnelEvent(funnelConfig4, customFields) -- inferred equivalent call
end

return OneByTwoTileTelemetry