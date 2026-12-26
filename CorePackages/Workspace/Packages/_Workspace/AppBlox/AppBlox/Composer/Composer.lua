local foundation = game:GetService("CorePackages").Packages._Index.Foundation.Foundation
local parent = foundation.Parent

local React = require(parent.React)

local components = foundation.Components
local InputField = require(components.InputField)
local Types = require(foundation.Components.Types)

local ComposerTextInput = require(script.Parent.ComposerTextInput)
local AppBlox = script:FindFirstAncestor("AppBlox")
local FFlagComposerHeader = require(AppBlox.Parent.SharedFlags).FFlagComposerHeader
local useTextInputVariants = require(components.TextInput.useTextInputVariants)
local useTokens = require(foundation.Providers.Style.useTokens)
local withCommonProps = require(foundation.Utility.withCommonProps)
local withDefaults = require(foundation.Utility.withDefaults)

local InputSize = require(foundation.Enums.InputSize)

local v = {
	size = InputSize.Large,
	minLines = 1,
	maxLines = 5,
	testId = "--app-blox-composer",
}

local function Composer(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local textInputVariants = useTextInputVariants(tokens, result.size, result.variant)
	local isDisabled = result.leadingElement == nil
		and result.trailingElement == nil
		and result.footerElement == nil
		and (not FFlagComposerHeader or result.headerElement == nil)
		and result.isDisabled

	return React.createElement(
		InputField,
		withCommonProps(result, {
			width = if result.width then result.width else nil,
			label = result.label,
			hint = result.hint,
			hasError = result.hasError,
			isDisabled = isDisabled,
			isRequired = result.isRequired,

			input = function(ref)
				return React.createElement(ComposerTextInput, {
					size = result.size,
					variant = result.variant,
					minLines = result.minLines,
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
					footerElement = result.footerElement,
					headerElement = if FFlagComposerHeader then result.headerElement else nil,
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

return React.memo(React.forwardRef(Composer))