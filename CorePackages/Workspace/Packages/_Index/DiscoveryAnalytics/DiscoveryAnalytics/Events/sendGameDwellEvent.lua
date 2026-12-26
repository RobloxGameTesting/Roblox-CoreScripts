local TelemetryService = game:GetService("TelemetryService")

local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local getPlatformTarget = require(parent.Analytics).getPlatformTarget

local throttlingPercentage = game:DefineFastInt("LuaAppSduiGameDwellThrottlingPercentage", 10000)

local dict = {
	gameDwellStart = {
		eventName = "gameDwellStart",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 26, 11, 3 },
		description = "Starts observed game tile dwell on opted-in SDUI collections",
	},
	gameDwellEnd = {
		eventName = "gameDwellEnd",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 26, 11, 3 },
		description = "Ends observed game tile dwell on opted-in SDUI collections",
	},
}

return function(key: string, customFields, eventContext: string)
	TelemetryService:LogEvent(dict[key], {
		eventContext = eventContext,
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		customFields = customFields,
		legacyOverrideTargetForEventIngest = getPlatformTarget(),
	})
end