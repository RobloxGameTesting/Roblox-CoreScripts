local TelemetryService = game:GetService("TelemetryService")

local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local FFlagLuaAppPlayButtonLoadingDurationTelemetry = require(parent.SharedFlags).FFlagLuaAppPlayButtonLoadingDurationTelemetry

local v = {
	eventName = "invalidPlayIntent",
	backends = { "EventIngest" },
	throttlingPercentage = game:DefineFastInt("LuaAppInvalidPlayIntentThrottlingHundredthsPercent", 10000),

	lastUpdated = { 26, 3, 18 },
	description = "Fires when the user clicks on a Play Button that is in an invalid state to play (i.e. Loading)",
}

local strictInterface = t.strictInterface({
	universeId = t.string,
	playButtonState = t.string,
	playabilityStatus = t.optional(t.string),
	pageName = if FFlagLuaAppPlayButtonLoadingDurationTelemetry then t.optional(t.string) else nil,
})

return function(eventContext: string, data)
	local success, result = strictInterface(data)
	if not success then
		DiscoveryEventErrorLogger.reportError("InvalidPlayIntentInvalidInterface", result)
	end

	TelemetryService:LogEvent(v, {
		eventContext = eventContext,
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddSessionInfo,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		customFields = if FFlagLuaAppPlayButtonLoadingDurationTelemetry
			then data
			else {
				universeId = data.universeId,
				playButtonState = data.playButtonState,
				playabilityStatus = data.playabilityStatus,
			},
	})
end