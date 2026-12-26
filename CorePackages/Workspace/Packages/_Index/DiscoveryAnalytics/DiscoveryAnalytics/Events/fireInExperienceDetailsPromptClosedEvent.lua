local TelemetryService = game:GetService("TelemetryService")
local parent = script:FindFirstAncestor("DiscoveryAnalytics").Parent

local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local FFlagLuaAppIedpSendPoints = require(parent.SharedFlags).FFlagLuaAppIedpSendPoints

local throttlingPercentage = game:DefineFastInt("InExperienceDetailsPromptClosedHundredthsPercent", 0)

local strictInterface = t.strictInterface({
	targetUniverseId = t.string,
	closeReason = t.string,
	isFullyLoaded = t.boolean,
	targetRootPlaceId = t.optional(t.number),
	gameInfoErrorType = t.optional(t.string),
	isPlayable = t.optional(t.boolean),
	playabilityStatus = t.optional(t.string),
})

local v = {
	eventName = "inExperienceDetailsPromptClosed",
	backends = if FFlagLuaAppIedpSendPoints then { "EventIngest", "Points" } else { "EventIngest" },
	throttlingPercentage = throttlingPercentage,
	lastUpdated = if FFlagLuaAppIedpSendPoints then { 25, 11, 19 } else { 25, 11, 11 },
	description = "Fires when the in-experience details prompt is closed",
}

local function fireInExperienceDetailsPromptClosedEvent(customFields)
	local success, result = strictInterface(customFields)

	if not success then
		DiscoveryEventErrorLogger.reportError("InExperienceDetailsPromptClosedInvalidInterface", result)
	end

	TelemetryService:LogEvent(v, {
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddUniverseId,
			Enum.TelemetryStandardizedField.AddOsInfo,
		},
		customFields = customFields,
	})
end

return fireInExperienceDetailsPromptClosedEvent