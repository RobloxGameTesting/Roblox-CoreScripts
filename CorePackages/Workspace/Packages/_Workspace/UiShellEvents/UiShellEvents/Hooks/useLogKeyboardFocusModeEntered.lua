local UiShellEvents = script:FindFirstAncestor("UiShellEvents")
local parent = UiShellEvents.Parent
local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local TelemetryService = game:GetService("TelemetryService")

local v = {
	eventName = "KeyboardFocusModeEnteredCounter",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = "2026-06-22",
	description = "Counts # of sessions that use keyboard mode.",
}

local v2 = {
	eventName = "KeyboardFocusModeEnteredEvent",
	backends = { "EventIngest" },
	throttlingPercentage = 10000,
	lastUpdated = "2026-06-22",
	description = "Tracks % of DAUs that use keyboard mode.",
}

local function useLogKeyboardFocusModeEntered()
	local lastInputMode = FocusNavigationUtils.useLastInputMode()
	local lastInputMethod = FocusNavigationUtils.useLastInputMethod()
	local ref = React.useRef(false)

	React.useEffect(function()
		if not ref.current and lastInputMode == "Focus" and lastInputMethod == "Keyboard" then
			ref.current = true

			TelemetryService:LogEvent(v2, {
				customFields = {},
				standardizedFields = {
					Enum.TelemetryStandardizedField.AddOsInfo,
					Enum.TelemetryStandardizedField.AddSessionInfo,
				},
			})
			TelemetryService:LogCounter(v, {
				customFields = {},
				standardizedFields = {
					Enum.TelemetryStandardizedField.AddOsInfo,
					Enum.TelemetryStandardizedField.AddSessionInfo,
				},
			})
		end
	end, { lastInputMode, lastInputMethod })
end

return useLogKeyboardFocusModeEntered