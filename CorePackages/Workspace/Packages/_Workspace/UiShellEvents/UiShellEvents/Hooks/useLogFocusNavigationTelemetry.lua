local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local UiShellEvents = script:FindFirstAncestor("UiShellEvents")
local parent = UiShellEvents.Parent
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local focusNavigationTelemetry = require(UiShellEvents.Analytics.focusNavigationTelemetry)

local defineFastFlag = game:DefineFastFlag("LogFocusNavExitTriggerKey", false)

local function isHoldAction(eventName: string): boolean -- 1 equivalent call inferred from this helper
	return string.find(eventName, "^HoldTo") ~= nil
end

local function getFocusNavEntryExitInputType(lastInputMethod) -- 1 equivalent call inferred from this helper
	local preferredInput = UserInputService.PreferredInput
	if preferredInput == Enum.PreferredInput.Gamepad then
		return "Gamepad"
	end
	return if lastInputMethod ~= "None" then lastInputMethod else nil
end

local function isFocusNavActive(lastInputMode, hasSelectedCoreObject: boolean, gamepadCursorEnabled: boolean): boolean -- 2 equivalent calls inferred from this helper
	return lastInputMode == "Focus" or hasSelectedCoreObject and not gamepadCursorEnabled
end

local function useLogFocusNavigationTelemetry(page: string?)
	local lastInputMode, v = FocusNavigationUtils.useLastInputMode()
	local lastInputMethod = FocusNavigationUtils.useLastInputMethod()
	local gamepadCursorEnabled = FocusNavigationUtils.useGamepadCursorEnabled()

	local ref = React.useRef(false)
	local ref2 = React.useRef(nil)

	React.useEffect(function()
		if not ref.current and lastInputMode == "Focus" and lastInputMethod == "Keyboard" then
			ref.current = true
			focusNavigationTelemetry.logKeyboardFocusModeEntered()
		end
	end, { lastInputMode, lastInputMethod })

	React.useEffect(function()
		local function logFocusNavEntryExit()
			local current = ref2.current
			local focusNavActive = isFocusNavActive( -- inferred equivalent call
				lastInputMode,
				GuiService.SelectedCoreObject ~= nil,
				gamepadCursorEnabled
			)
			local focusNavEntryExitInputType = getFocusNavEntryExitInputType(lastInputMethod) -- inferred equivalent call

			if focusNavActive and current == nil then
				if defineFastFlag then
					local triggerKey = if focusNavEntryExitInputType == "Keyboard" then v else nil
					ref2.current = {
						inputType = focusNavEntryExitInputType,
						startTime = os.clock(),
						triggerKey = triggerKey,
					}
					focusNavigationTelemetry.logFocusNavToggled({
						entry = "enter",
						input_type = focusNavEntryExitInputType,
						page = page,
						keyboard_navigation_trigger = if triggerKey then triggerKey.Name else nil,
					})
				else
					ref2.current = { inputType = focusNavEntryExitInputType, startTime = os.clock() }
					focusNavigationTelemetry.logFocusNavToggled({
						entry = "enter",
						input_type = focusNavEntryExitInputType,
						page = page,
						keyboard_navigation_trigger =
							if focusNavEntryExitInputType == "Keyboard" and v then v.Name else nil,
					})
				end
			elseif not focusNavActive and current ~= nil then
				ref2.current = nil
				focusNavigationTelemetry.logFocusNavToggled({
					entry = "exit",
					input_type = focusNavEntryExitInputType,
					page = page,
					keyboard_navigation_trigger =
						if defineFastFlag and current.triggerKey then current.triggerKey.Name else nil,

					keyboard_navigation_duration = if current.inputType == "Keyboard"
						then math.floor((os.clock() - current.startTime) * 1000)
						else nil,
				})
			end
		end

		logFocusNavEntryExit()
		local selectedCoreObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedCoreObject")
			:Connect(logFocusNavEntryExit)
		return function()
			selectedCoreObjectChangedConnection:Disconnect()
		end
	end, { lastInputMode, lastInputMethod, v, gamepadCursorEnabled, page })

	local callback = React.useCallback(
		function(action: string, p, p2)
			if not isFocusNavActive(lastInputMode, true, gamepadCursorEnabled) then -- inferred equivalent call
				return
			end

			focusNavigationTelemetry.logFocusNavShortcutToggle({
				btn = if p then p.Name else "Unknown",
				action = action,
				page = page,
				input_type = if p2 then FocusNavigationUtils.getInputMethod(p2) else nil,
			})
		end,
		{ lastInputMode, gamepadCursorEnabled, page }
	)

	React.useEffect(function()
		local buttonHoldCompletedSignalConnection = FocusNavigationUtils.ButtonHoldCompletedSignal:connect(callback)
		return function()
			buttonHoldCompletedSignalConnection:disconnect()
		end
	end, { callback })

	local callback2 = React.useCallback(function(data)
		local eventData = data.eventData

		if
			not data.synthetic
			and eventData
			and eventData.UserInputState == Enum.UserInputState.Begin
			and not isHoldAction(data.eventName) -- inferred equivalent call
		then
			callback(data.eventName, eventData.KeyCode, eventData.UserInputType)
		end
	end, { callback })
	ReactFocusNavigation.useEventDispatched(callback2)
end

return useLogFocusNavigationTelemetry