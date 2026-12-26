local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local LoggingProtocol = require(parent.LoggingProtocol)

local Types = require(AmpV2Wizard.Types)
local WizardEventNames = require(AmpV2Wizard.WizardEventNames)

local throttlingPercentage = game:DefineFastInt("AmpV2WizardEventThrottleHundredthsPercent", 10000)

local function flattenParams(items)
	local result = {}
	if items == nil then
		return result
	end
	for k, item in items do
		local typeName = type(item)
		if typeName == "string" or typeName == "number" or typeName == "boolean" then
			result[k] = item
		end
	end
	return result
end

local function makeConfig(eventName: string)
	return {
		eventName = eventName,
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 2026, 8, 19 },
		description = "AMP v2 wizard funnel events",
	}
end

local function createSendWizardEvent(default) -- 1 equivalent call inferred from this helper
	return function(eventName: string, items)
		default:logRobloxTelemetryEvent(
			makeConfig(eventName),
			nil,
			flattenParams(items),
			WizardEventNames.CONTEXT
		)
	end
end

return {
	flattenParams = flattenParams,
	createSendWizardEvent = createSendWizardEvent,
	default = createSendWizardEvent(LoggingProtocol.default), -- inferred equivalent call
}