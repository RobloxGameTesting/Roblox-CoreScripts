local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local calculateAdjacentStepValue = require(Foundation.Components.InternalSlider.calculateAdjacentStepValue)
local formatInputSliderValue = require(script.Parent.formatInputSliderValue)

local Services = require(Foundation.Utility.Wrappers.Services)

local OnChangeCallbackReason = require(Foundation.Enums.OnChangeCallbackReason)

local SliderStepDirection = require(Foundation.Components.InternalSlider.SliderStepDirection)

local function parseTypedValue(text: string): number? -- 1 equivalent call inferred from this helper
	local number = tonumber(text)

	if number ~= number then
		return nil
	end
	return number
end

local function getArrowKeyDirection(keyCode) -- 1 equivalent call inferred from this helper
	if keyCode == Enum.KeyCode.Up then
		return SliderStepDirection.Increment
	elseif keyCode == Enum.KeyCode.Down then
		return SliderStepDirection.Decrement
	end
	return nil
end

local function useTypedValueSteps(data)
	local callback = React.useCallback(function(state, p)
		local value = data.getValue()

		local typedValue
		if state.Text ~= formatInputSliderValue(value) then
			typedValue = parseTypedValue(state.Text) -- inferred equivalent call
		end

		local value2 = if typedValue then math.clamp(typedValue, data.range.Min, data.range.Max) else value

		local v
		if data.step then
			v = calculateAdjacentStepValue(value2, p, data.range, data.step)
		else
			v = math.clamp(
				value2 + (if p == SliderStepDirection.Increment then data.defaultStep else -data.defaultStep),
				data.range.Min,
				data.range.Max
			)
		end

		local text = formatInputSliderValue(v)
		state.Text = text
		state.CursorPosition = utf8.len(text) + 1
		state.SelectionStart = -1
		data.changeValue(v, OnChangeCallbackReason.Keyboard)
	end, { data.getValue, data.changeValue, data.range, data.step, data.defaultStep })

	React.useEffect(function()
		if not data.isTyping or data.isDisabled then
			return
		end

		local inputBeganConnection = Services.UserInputService.InputBegan:Connect(function(input)
			local arrowKeyDirection = getArrowKeyDirection(input.KeyCode) -- inferred equivalent call
			local current = data.textBoxRef.current
			if arrowKeyDirection ~= nil and current ~= nil and current:IsFocused() then
				callback(current, arrowKeyDirection)
			end
		end)
		return function()
			inputBeganConnection:Disconnect()
		end
	end, { data.isTyping, data.isDisabled, data.textBoxRef, callback })
end

return useTypedValueSteps