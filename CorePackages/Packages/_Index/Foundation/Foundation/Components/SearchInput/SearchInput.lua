local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local Components = Foundation.Components
local Icon = require(Components.Icon)
local InternalTextInput = require(Components.InternalTextInput)
local Types = require(Components.Types)
local View = require(Components.View)

local Constants = require(Foundation.Constants)
local Translator = require(Foundation.Utility.Localization.Translator)
local useScaledValue = require(Foundation.Utility.useScaledValue)
local useTextInputVariants = require(Foundation.Components.TextInput.useTextInputVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local InputSize = require(Foundation.Enums.InputSize)

local InputVariant = require(Foundation.Enums.InputVariant)

local Radius = require(Foundation.Enums.Radius)

local SearchInputShape = require(Foundation.Enums.SearchInputShape)

local radiuses = {
	[SearchInputShape.Pill] = Radius.Circle,
	[SearchInputShape.Box] = Radius.None,
}

local v = {
	size = InputSize.Medium,
	variant = InputVariant.Standard,
	shape = SearchInputShape.Pill,
	hasClearButton = true,
	testId = "--foundation-search-input",
}

local function SearchInput(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local textInputVariants = useTextInputVariants(tokens, result.size, result.variant)
	local scaledValue = useScaledValue(Constants.DEFAULT_INPUT_FIELD_WIDTH_PIXELS)

	local udim = React.useMemo(
		function()
			return UDim2.fromOffset(0, (textInputVariants.container.minHeight - tokens.Stroke.Standard) / 2)
		end,
		{
			textInputVariants.container.minHeight,
			tokens.Stroke.Standard,
		}
	)

	return React.createElement(
		View,
		withCommonProps(result, {
			Size = if result.width
				then UDim2.new(result.width, UDim.new(0, 0))
				else UDim2.new(UDim.new(0, scaledValue), UDim.new(0, 0)),
			tag = "auto-y",
		}),
		{
			Input = React.createElement(InternalTextInput, {
				ref = ref,
				hasError = result.hasError,
				isDisabled = result.isDisabled,
				hasClearButton = result.hasClearButton,
				text = result.text,
				size = result.size,
				radius = radiuses[result.shape],
				variant = result.variant,
				horizontalPadding = {
					left = textInputVariants.container.horizontalPadding,
					right = textInputVariants.container.horizontalPadding,
				},
				onChanged = result.onChanged,
				onFocus = result.onFocusGained,
				onFocusLost = result.onFocusLost,
				placeholder = if result.placeholder
					then result.placeholder
					else Translator:FormatByKey("CommonUI.Controls.Action.Search"),
				leadingElement = React.createElement(View, {
					Position = udim,
					tag = "anchor-center-left auto-xy",
				}, {
					Icon = React.createElement(Icon, {
						name = BuilderIcons.Icon.MagnifyingGlass,
						size = result.size,
						testId = `{result.testId}--search-icon`,
					}),
				}),
				testId = `{result.testId}--input`,
			}),
		}
	)
end

return React.memo(React.forwardRef(SearchInput))