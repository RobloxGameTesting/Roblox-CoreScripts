local foundation = game:GetService("CorePackages").Packages._Index.Foundation.Foundation
local parent = foundation.Parent

local React = require(parent.React)

local components = foundation.Components
local InputField = require(components.InputField)
local Types = require(foundation.Components.Types)

local ChatInternalTextInput = require(script.Parent.ChatInternalTextInput)
local useTextInputVariants = require(components.TextInput.useTextInputVariants)
local useTokens = require(foundation.Providers.Style.useTokens)
local withCommonProps = require(foundation.Utility.withCommonProps)
local withDefaults = require(foundation.Utility.withDefaults)

local InputSize = require(foundation.Enums.InputSize)

local v = {
	size = InputSize.Large,
	maxLines = 5,
	testId = "--build-experience-chat-text-area",
}

local function ChatTextArea(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local textInputVariants = useTextInputVariants(tokens, result.size, result.variant)

	return React.createElement(
		InputField,
		withCommonProps(result, {
			width = if result.width then result.width else nil,
			label = result.label,
			hint = result.hint,
			hasError = result.hasError,
			isDisabled = result.leadingElement == nil and result.trailingElement == nil and result.isDisabled,
			isRequired = result.isRequired,

			input = function(ref)
				return React.createElement(ChatInternalTextInput, {
					size = result.size,
					variant = result.variant,
					maxLines = result.maxLines,
					alwaysMultiLine = true,
					manualFocusRelease = true,
					trailingAlignBottom = result.trailingElement ~= nil,
					composerDebug = result.composerDebug,
					focusBehavior = result.focusBehavior,
					onFocus = result.onFocusGained,
					onFocusLost = result.onFocusLost,
					onReturnPressed = result.onReturnPressed,
					onChanged = result.onChanged,
					text = result.text,
					hasError = result.hasError,
					isDisabled = result.isDisabled,
					hasClearButton = result.hasClearButton,
					placeholder = result.placeholder,
					horizontalPadding = {
						left = if result.leadingElement
							then UDim.new(0, tokens.Padding.XSmall)
							else UDim.new(0, tokens.Padding.Large),
						right = if result.trailingElement
							then UDim.new(0, tokens.Padding.XSmall)
							else textInputVariants.container.horizontalPadding,
					},
					textPaddingOnParent = true,
					leadingElement = result.leadingElement,
					trailingElement = result.trailingElement,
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

return React.memo(React.forwardRef(ChatTextArea))