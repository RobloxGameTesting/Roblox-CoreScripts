local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Components = Foundation.Components
local InputField = require(Components.InputField)
local InternalTextInput = require(Components.InternalTextInput)
local Types = require(Foundation.Components.Types)

local getInputTextSize = require(Foundation.Utility.getInputTextSize)
local useTextInputVariants = require(Components.TextInput.useTextInputVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local InputSize = require(Foundation.Enums.InputSize)

local InputVariant = require(Foundation.Enums.InputVariant)

local ControlState = require(Foundation.Enums.ControlState)

local v = {
	size = InputSize.Medium,
	numLines = 3,
	testId = "--foundation-text-area",
}

local function TextArea(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local textInputVariants = useTextInputVariants(tokens, result.size, result.variant)

	return React.createElement(
		InputField,
		withCommonProps(result, {
			width = if result.width then result.width else nil,
			label = result.label,
			size = getInputTextSize(result.size),
			hint = result.hint,
			hasError = result.hasError,
			isDisabled = result.isDisabled,
			isRequired = result.isRequired,

			input = function(ref)
				return React.createElement(InternalTextInput, {
					inputRef = result.inputRef,
					size = result.size,
					variant = result.variant,
					numLines = result.numLines,
					focusBehavior = result.focusBehavior,
					onFocus = result.onFocusGained,
					onFocusLost = result.onFocusLost,
					onChanged = result.onChanged,
					text = result.text,
					hasError = result.hasError,
					isDisabled = result.isDisabled,
					hasClearButton = result.hasClearButton,
					placeholder = result.placeholder,
					horizontalPadding = {
						left = textInputVariants.container.horizontalPadding,

						right = textInputVariants.container.horizontalPadding - UDim.new(0, tokens.Size.Size_150),
					},
					LayoutOrder = 2,
					ref = ref,
					testId = `{result.testId}--input`,
				})
			end,
			textBoxRef = result.textBoxRef,
			ref = ref,
		})
	)
end

return React.memo(React.forwardRef(TextArea))