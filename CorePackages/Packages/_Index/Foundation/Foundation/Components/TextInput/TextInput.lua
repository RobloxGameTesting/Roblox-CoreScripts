local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Components = Foundation.Components
local Icon = require(Components.Icon)
local IconButton = require(Components.IconButton)
local InputField = require(Components.InputField)
local InternalTextInput = require(Components.InternalTextInput)
local Types = require(Foundation.Components.Types)
local View = require(Components.View)

local useTextInputVariants = require(Foundation.Components.TextInput.useTextInputVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local InputSize = require(Foundation.Enums.InputSize)

local InputVariant = require(Foundation.Enums.InputVariant)

local getInputTextSize = require(Foundation.Utility.getInputTextSize)

local ControlState = require(Foundation.Enums.ControlState)

local v = {
	size = InputSize.Large,
	testId = "--foundation-text-input",
}

local function TextInput(input, ref)
	local result = withDefaults(input, v)
	local tokens = useTokens()
	local textInputVariants = useTextInputVariants(tokens, result.size, result.variant)

	return React.createElement(
		InputField,
		withCommonProps(result, {
			width = result.width,
			ref = ref,
			label = result.label,
			size = getInputTextSize(result.size),
			isRequired = result.isRequired,
			isDisabled = result.isDisabled,
			hasError = result.hasError,
			hint = result.hint,
			textBoxRef = result.textBoxRef,

			input = function(ref)
				return React.createElement(InternalTextInput, {
					ref = ref,
					inputRef = result.inputRef,
					hasError = result.hasError,
					isDisabled = result.isDisabled,
					hasClearButton = result.hasClearButton,
					text = result.text,
					textInputType = result.textInputType,
					focusBehavior = result.focusBehavior,
					size = result.size,
					variant = result.variant,
					Selectable = result.Selectable,
					NextSelectionUp = result.NextSelectionUp,
					NextSelectionDown = result.NextSelectionDown,
					NextSelectionLeft = result.NextSelectionLeft,
					NextSelectionRight = result.NextSelectionRight,
					horizontalPadding = {
						left = textInputVariants.container.horizontalPadding,
						right = textInputVariants.container.horizontalPadding,
					},
					onChanged = result.onChanged,
					onFocus = result.onFocusGained,
					onFocusLost = result.onFocusLost,
					onReturnPressed = result.onReturnPressed,
					placeholder = result.placeholder,
					leadingElement = if result.leadingIcon
						then React.createElement(
							View,
							{ tag = "row align-y-center size-0-full auto-x" },
							React.createElement(Icon, {
								name = result.leadingIcon,
								style = textInputVariants.icon.style,
								size = textInputVariants.icon.size,
							})
						)
						else nil,

					trailingElement = if result.iconTrailing
						then React.createElement(
							View,
							{ tag = "row align-y-center size-0-full auto-x" },
							if type(result.iconTrailing) == "table" and result.iconTrailing.onActivated then React.createElement(IconButton, {
								onActivated = result.iconTrailing.onActivated,
								isDisabled = result.isDisabled,
								size = textInputVariants.icon.size,
								icon = result.iconTrailing.name,
								testId = `{result.testId}--trailing-icon-button`,
							}) else React.createElement(Icon, {
								name = if type(result.iconTrailing) == "table"
									then result.iconTrailing.name
									else result.iconTrailing,
								style = textInputVariants.icon.style,
								size = textInputVariants.icon.size,
							})
						)
						else nil,

					testId = `{result.testId}--internal-text-input`,
				})
			end,
		})
	)
end

return React.memo(React.forwardRef(TextInput))