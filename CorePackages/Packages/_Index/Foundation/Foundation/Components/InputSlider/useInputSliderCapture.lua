local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local useSliderCapture = require(Foundation.Components.InternalSlider.useSliderCapture)

local InputMode = require(Foundation.Utility.Input.InputMode)

local OnChangeCallbackReason = require(Foundation.Enums.OnChangeCallbackReason)

local function useInputSliderCapture(data)
	local ref = React.useRef(0)

	local onStep = React.useCallback(function(_: number, p: number)
		if data.step == nil then
			local value = data.getValue()
			local sign = math.sign(p - value)
			p = math.clamp(value + sign * 1, data.range.Min, data.range.Max)
		end
		data.changeValue(p, OnChangeCallbackReason.Keyboard)
	end, { data.getValue, data.changeValue, data.step, data.range })

	local onExit = React.useCallback(function()
		data.changeValue(ref.current, OnChangeCallbackReason.Keyboard)
	end, { data.changeValue })

	local sliderCapture = useSliderCapture({
		thumbCount = 1,
		getValue = data.getValue,
		onStep = onStep,
		range = data.range,
		step = data.step or 1,
		isVertical = false,
		isDisabled = data.isDisabled,
		lastInputMode = data.lastInputMode,
		isListeningForCaptureKeys = false,
		onExit = onExit,
	})

	React.useEffect(function()
		if sliderCapture.isCaptured and data.isFocused then
			sliderCapture.endCapture()
		end
	end, { sliderCapture.isCaptured, data.isFocused, sliderCapture.endCapture })

	local startCapture = React.useCallback(function()
		ref.current = data.getValue()
		sliderCapture.startCapture()
	end, { data.getValue, sliderCapture.startCapture })

	return {
		isCaptured = sliderCapture.isCaptured,
		startCapture = startCapture,
		commitCapture = sliderCapture.endCapture,
		fieldRef = sliderCapture.focusTargetRef,
	}
end

return useInputSliderCapture