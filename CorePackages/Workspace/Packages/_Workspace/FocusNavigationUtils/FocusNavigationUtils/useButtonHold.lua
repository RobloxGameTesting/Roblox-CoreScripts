local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local parent = FocusNavigationUtils.Parent

local ArgCheck = require(parent.ArgCheck)
local ButtonHoldStateEnum = require(FocusNavigationUtils.ButtonHoldStateEnum)
local ButtonHoldCompletedSignal = require(FocusNavigationUtils.ButtonHoldCompletedSignal)
local FFlagEnableFocusNavTelemetry = require(parent.SharedFlags).FFlagEnableFocusNavTelemetry

local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)

local function useFakeCancelHoldAfterBlur(guiObject, callback, callback2)
	local callback3 = React.useCallback(function()
		callback({
			eventData = { UserInputState = Enum.UserInputState.End },
		})
		callback2()
	end, { callback, callback2 })

	React.useEffect(function()
		if guiObject and guiObject:IsA("GuiObject") then
			local selectionLostConnection = guiObject.SelectionLost:Connect(callback3)
			return function()
				selectionLostConnection:Disconnect()
			end
		end
		return function() end
	end, { guiObject, callback3 })
end

local function useButtonHold(p: number, durationSeconds: number, allowReleaseAfterHold: boolean?)
	ArgCheck.assert(p >= 0, "signalHoldIntentSeconds must be greater than or equal to 0")
	ArgCheck.assert(durationSeconds > 0, "signalHoldCompleteSeconds must be greater than 0")
	ArgCheck.assert(
		p < durationSeconds,
		"signalHoldIntentSeconds should be less than signalHoldCompleteSeconds"
	)
	local holdState, setHoldState = React.useState(ButtonHoldStateEnum.NOT_HELD)
	local ref = React.useRef(nil)

	local holdTime, setHoldTime = React.useBinding(0)
	local state, setState = React.useState(nil)
	local ref2
	if FFlagEnableFocusNavTelemetry then
		ref2 = React.useRef(nil)
	end

	local onPress = React.useCallback(function()
		ref.current = tick()
		setHoldState(ButtonHoldStateEnum.JUST_PRESSED)
	end, {})

	local onStep = React.useCallback(function(_)
		local now = tick()
		ArgCheck.assert(ref.current ~= nil, "startTime.current should not be nil")
		if ref.current then
			ArgCheck.assert(
				now >= ref.current,
				"startTime.current should be less than or equal to tick()"
			)
			setHoldTime(now - ref.current)
		end
		if holdTime:getValue() >= p then
			setHoldState(ButtonHoldStateEnum.HOLDING)
		end
	end, { holdTime, p })

	local onComplete = React.useCallback(function()
		setHoldTime(durationSeconds)
		ref.current = nil
		setHoldState(ButtonHoldStateEnum.COMPLETED)
		if FFlagEnableFocusNavTelemetry and ref2 and ref2.current then
			local current = ref2.current
			ButtonHoldCompletedSignal:fire(current.eventName, current.keyCode, current.userInputType)
		end
	end, { durationSeconds })

	local callback = React.useCallback(function()
		setHoldTime(0)
		ref.current = nil
		setHoldState(ButtonHoldStateEnum.NOT_HELD)
	end, {})

	local callback2 = React.useCallback(
		InputHandlers.handleInput({
			hold = {
				durationSeconds = durationSeconds,
				onStep = onStep,
				onComplete = onComplete,
				allowReleaseAfterHold = allowReleaseAfterHold,
			},
			onPress = onPress,
			onRelease = callback,
		}),
		{
			callback,
			onStep,
			onComplete,
			durationSeconds,
			allowReleaseAfterHold,
		}
	)

	local eventHandler = React.useCallback(function(data)
		setState(data.targetInstance)
		if FFlagEnableFocusNavTelemetry and ref2 and data.eventName then
			ref2.current = {
				eventName = data.eventName,
				keyCode = if data.eventData then data.eventData.KeyCode else nil,
				userInputType = if data.eventData then data.eventData.UserInputType else nil,
			}
		end
		callback2(data)
	end, { callback2 })

	useFakeCancelHoldAfterBlur(state, callback2, callback)

	return {
		eventHandler = eventHandler,
		holdState = holdState,
		holdTime = holdTime,
		holdProgress = holdTime:map(function(value: number)
			return value / durationSeconds
		end),

		cancelHold = callback,
	}
end

return useButtonHold