local TelemetryService = game:GetService("TelemetryService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local InteractionFeedback = script:FindFirstAncestor("InteractionFeedback")
local parent = InteractionFeedback.Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local throttlingPercentage = game:DefineFastInt("HapticTriggerAttemptThrottleHundredthsPercent", 0)

local interface = t.interface({
	hapticType = t.string,
	contextKey = t.string,
	interactionType = t.string,
})

return function(customFields, eventContext: string)
	if not eventContext then
		DiscoveryEventErrorLogger.reportError("HapticTriggerAttemptInvalidInterface", "event is missing context")
	end

	local success, result = interface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("HapticTriggerAttemptInvalidInterface", result)
	end

	local v = {
		eventName = "hapticTriggerAttempt",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 25, 10, 21 },
		description = "User has taken an action that may have triggered haptic feedback",
	}

	local standardizedFields = {
		Enum.TelemetryStandardizedField.AddOsInfo,
		Enum.TelemetryStandardizedField.AddSessionInfo,
	}

	local hapticStrength = UserGameSettings.HapticStrength
	customFields.hapticEnabledByUser = hapticStrength > 0
	customFields.hapticStrength = hapticStrength

	TelemetryService:LogEvent(v, {
		eventContext = eventContext,
		standardizedFields = standardizedFields,
		customFields = customFields,
	})
end