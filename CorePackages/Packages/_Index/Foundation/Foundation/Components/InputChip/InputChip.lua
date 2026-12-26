local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local ActionAffordance = require(Foundation.Components.ActionAffordance)
local ActionAffordanceAction = require(Foundation.Enums.ActionAffordanceAction)
local ActionAffordanceVariant = require(Foundation.Enums.ActionAffordanceVariant)
local CloseAffordance = require(Foundation.Components.CloseAffordance)
local CloseAffordanceVariant = require(Foundation.Enums.CloseAffordanceVariant)
local Flags = require(Foundation.Utility.Flags)
local InputSize = require(Foundation.Enums.InputSize)

local Constants = require(Foundation.Constants)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useInputChipVariants = require(script.Parent.useInputChipVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = {
	size = InputSize.Medium,
	isDisabled = false,
	testId = "--foundation-input-chip",
}

local function InputChip(input, ref)
	local result = withDefaults(input, v)
	local tokens = useTokens()
	local inputChipVariants = useInputChipVariants(tokens, result.size)

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = inputChipVariants.container.tag,
			GroupTransparency = if result.isDisabled then Constants.DISABLED_TRANSPARENCY else nil,
			ref = ref,
		}),
		{
			Text = React.createElement(Text, {
				Text = result.text,
				textStyle = inputChipVariants.text.contentStyle,
				tag = inputChipVariants.text.tag,
				padding = inputChipVariants.text.padding,
				LayoutOrder = 1,
				testId = `{result.testId}--text`,
			}),
			Close = React.createElement(View, {
				tag = inputChipVariants.close.tag,
				padding = inputChipVariants.close.padding,
				LayoutOrder = 2,
				testId = `{result.testId}--close-container`,
			}, {
				CloseAffordance = if Flags.FoundationDeprecateCloseAffordance
					then React.createElement(ActionAffordance, {
						onActivated = if result.isDisabled then nil else result.onClose,
						action = ActionAffordanceAction.Dismiss,
						size = InputSize.XSmall,
						variant = ActionAffordanceVariant.UtilityCompact,
						Selectable = if result.isDisabled then false else nil,
						LayoutOrder = 1,
						testId = `{result.testId}--close`,
					})
					else React.createElement(CloseAffordance, {
						onActivated = if result.isDisabled then nil else result.onClose,
						size = InputSize.XSmall,
						variant = CloseAffordanceVariant.Utility,
						hasPadding = false,
						Selectable = if result.isDisabled then false else nil,
						LayoutOrder = 1,
						testId = `{result.testId}--close`,
					}),
			}),
		}
	)
end

return React.memo(React.forwardRef(InputChip))