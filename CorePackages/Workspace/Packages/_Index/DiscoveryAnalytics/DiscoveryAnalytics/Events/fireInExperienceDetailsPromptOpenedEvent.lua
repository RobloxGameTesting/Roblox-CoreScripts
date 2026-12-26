local TelemetryService = game:GetService("TelemetryService")
local parent = script:FindFirstAncestor("DiscoveryAnalytics").Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local FFlagLuaAppIedpSendPoints = require(parent.SharedFlags).FFlagLuaAppIedpSendPoints

local throttlingPercentage = game:DefineFastInt("InExperienceDetailsPromptOpenedHundredthsPercent", 0)

local strictInterface = t.strictInterface({ targetUniverseId = t.string })

local v = {
	eventName = "inExperienceDetailsPromptOpened",
	backends = if FFlagLuaAppIedpSendPoints then { "EventIngest", "Points" } else { "EventIngest" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = if FFlagLuaAppIedpSendPoints then { 25, 11, 19 } else { 25, 11, 11 },
	description = "Fires when the in-experience details prompt is opened",
}

local function fireInExperienceDetailsPromptOpenedEvent(customFields)
	local success, result = strictInterface(customFields)

	if not success then
		DiscoveryEventErrorLogger.reportError("InExperienceDetailsPromptOpenedInvalidInterface", result)
	end

	TelemetryService:LogEvent(v, {
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddUniverseId,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		customFields = customFields,
	})
end

return fireInExperienceDetailsPromptOpenedEvent