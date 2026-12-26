local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")

local parent = DiscoveryAnalytics.Parent
local LoggingProtocol = require(parent.LoggingProtocol)

local t = require(parent.t)

local reportWarning = require(DiscoveryAnalytics.Points.reportWarning)

local throttlingPercentage = game:DefineFastInt("LuaAppGameAttributionErrorEventThrottleHundrethsPercent", 0)

local strictInterface = t.strictInterface({
	errorType = t.string,
	clickedUniverseId = t.string,
	universeId = t.optional(t.string),
	gameSetTypeId = t.optional(t.string),
	gameSetTargetId = t.optional(t.string),
	sortIndex = t.number,
	sortEntryIndex = t.optional(t.number),
})

local v = {
	eventName = "GameAttributionError",
	backends = {
		LoggingProtocol.TelemetryBackends.Points,
		LoggingProtocol.TelemetryBackends.EventIngest,
	},
	throttlingPercentage = throttlingPercentage,
	lastUpdated = { 25, 7, 30 },
	description = "Tracks failures to resolve game attribution errors",
}

local function reportGameAttributionError(p, p2)
	local success, result = strictInterface(p2)

	if not success then
		reportWarning(LoggingProtocol.default, "EventLogging", result)
	end

	local default = LoggingProtocol.default
	default:logRobloxTelemetryEvent(v, {
		Enum.TelemetryStandardizedField.AddSessionInfo,
		Enum.TelemetryStandardizedField.AddOsInfo,
	}, p2, p)
end

return reportGameAttributionError