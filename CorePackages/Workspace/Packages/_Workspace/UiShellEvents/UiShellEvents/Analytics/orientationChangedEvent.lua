local UiShellEvents = script:FindFirstAncestor("UiShellEvents")
local parent = UiShellEvents.Parent
local Logger = require(UiShellEvents.Logger)
local t = require(parent.t)
local RobloxAppEnums = require(parent.RobloxAppEnums)

local defineFastFlag = game:DefineFastFlag("OrientationUseTelemetryService", false)
local TelemetryService = if defineFastFlag then game:GetService("TelemetryService") else nil

local strictInterface = t.strictInterface({
	deviceOrientation = t.string,
	experienceOrientation = t.optional(t.string),
	page = t.optional(t.string),
	viewportX = t.number,
	viewportY = t.number,
	universeId = t.optional(t.string),
	l2a_session_id = t.optional(t.string),
	l2b_session_id = t.optional(t.string),
	l2a_session_tag = t.optional(t.string),
	l2b_session_tag = t.optional(t.string),
})

game:DefineFastInt("UiShellOrientationChangedThrottleHundredthsPercent", 10000)

local v = {
	eventName = "uiShellOrientationChanged",
	backends = { "EventIngest" },
	throttlingPercentage = game:GetFastInt("UiShellOrientationChangedThrottleHundredthsPercent"),
	lastUpdated = { 2026, 5, 6 },
	description = "Fired when device or app orientation changes on mobile.",
	links = "",
}

return function(object, eventContext: string, customFields)
	local success, result = strictInterface(customFields)
	if not success then
		Logger:error(result)
	end

	if defineFastFlag and TelemetryService then
		TelemetryService:LogEvent(v, {
			eventContext = eventContext,
			customFields = customFields,
			standardizedFields = {
				Enum.TelemetryStandardizedField.AddSessionInfo,
				Enum.TelemetryStandardizedField.AddOsInfo,
			},
		})
	else
		object:sendEventDeferred(eventContext, "uiShellOrientationChanged", customFields)
	end
end