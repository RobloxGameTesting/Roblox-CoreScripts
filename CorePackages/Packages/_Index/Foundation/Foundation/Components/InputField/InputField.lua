local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Components = Foundation.Components
local HintText = require(Components.HintText)
local InputLabel = require(Components.InputLabel)
local Types = require(Components.Types)
local View = require(Components.View)

local useScaledValue = require(Foundation.Utility.useScaledValue)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local Constants = require(Foundation.Constants)

local InputLabelSize = require(Foundation.Enums.InputLabelSize)

local v = {
	size = InputLabelSize.Small,
	testId = "--foundation-input-field",
}

local function InputField(input, ref)
	local result = withDefaults(input, v)
	local scaledValue = useScaledValue(Constants.DEFAULT_INPUT_FIELD_WIDTH_PIXELS)
	local ref2 = React.useRef(nil)

	local onActivated = React.useCallback(function()
		if ref2.current and not ref2.current.getIsFocused() then
			ref2.current.focus()
		end
	end, {})

	React.useImperativeHandle(result.textBoxRef, function()
		if not ref2.current then
			return nil
		end

		return {
			focus = ref2.current.focus,
			releaseFocus = ref2.current.releaseFocus,
			getIsFocused = ref2.current.getIsFocused,
			getCursorPosition = ref2.current.getCursorPosition,
			getSelectionStart = ref2.current.getSelectionStart,
			setCursorPosition = ref2.current.setCursorPosition,
			setSelectionStart = ref2.current.setSelectionStart,
		}
	end, {})

	return React.createElement(
		View,
		withCommonProps(result, {
			Size =
				if not result.width then UDim2.fromOffset(scaledValue, 0) else UDim2.new(result.width, UDim.new(0, 0)),
			tag = "col gap-small auto-y",
			ref = ref,
		}),
		{
			Label = if #result.label > 0
				then React.createElement(InputLabel, {
					Text = result.label,
					size = result.size,
					isRequired = result.isRequired,
					isDisabled = result.isDisabled,
					onActivated = onActivated,
					LayoutOrder = 1,
					testId = `{result.testId}--label`,
				})
				else nil,

			InputWrapper = React.createElement(View, {
				tag = "size-full-0 auto-y",
				LayoutOrder = 2,
				testId = `{result.testId}--input-wrapper`,
			}, { Input = result.input(ref2) }),
			Hint = if result.hint
				then React.createElement(HintText, {
					text = result.hint,
					hasError = result.hasError,
					isDisabled = result.isDisabled,
					LayoutOrder = 3,
					testId = `{result.testId}--hint`,
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(InputField))