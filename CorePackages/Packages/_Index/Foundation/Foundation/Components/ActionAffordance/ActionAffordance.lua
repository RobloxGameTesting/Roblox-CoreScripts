local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Icon = require(Foundation.Components.Icon)
local React = require(parent.React)

local InputSize = require(Foundation.Enums.InputSize)

local icon = BuilderIcons.Icon
local IconVariant = BuilderIcons.IconVariant

local ActionAffordanceAction = require(Foundation.Enums.ActionAffordanceAction)

local ActionAffordanceVariant = require(Foundation.Enums.ActionAffordanceVariant)

local useTokens = require(Foundation.Providers.Style.useTokens)
local usePresentationContext = require(Foundation.Providers.Style.PresentationContext).usePresentationContext
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local Constants = require(Foundation.Constants)

local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local useActionAffordanceVariants = require(script.Parent.useActionAffordanceVariants)

local v = {
	isDisabled = false,
	size = InputSize.Medium,
	variant = ActionAffordanceVariant.OverMedia,
	action = ActionAffordanceAction.Dismiss,
	isCircular = false,
	testId = "--foundation-action-affordance",
}

local names = {
	[ActionAffordanceAction.Dismiss] = icon.X,
	[ActionAffordanceAction.Overflow] = icon.ThreeDotsHorizontal,
}

local function ActionAffordance(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local presentationContext = usePresentationContext()

	local actionAffordanceVariants = useActionAffordanceVariants(
		tokens,
		result.size,
		result.variant,
		presentationContext.colorNamespace,
		result.isCircular
	)
	local udim = UDim.new(0, actionAffordanceVariants.container.radius)

	local cursor = React.useMemo(function()
		return {
			radius = udim,
			offset = tokens.Size.Size_150,
			borderWidth = tokens.Stroke.Thicker,
		}
	end, { tokens, udim })

	return React.createElement(
		View,
		withCommonProps(result, {
			Size = actionAffordanceVariants.container.size,
			onActivated = result.onActivated,
			selection = {
				Selectable = not result.isDisabled and result.Selectable,
				NextSelectionUp = result.NextSelectionUp,
				NextSelectionDown = result.NextSelectionDown,
				NextSelectionLeft = result.NextSelectionLeft,
				NextSelectionRight = result.NextSelectionRight,
			},
			isDisabled = result.isDisabled,
			padding = actionAffordanceVariants.container.padding,
			cornerRadius = udim,
			stateLayer = actionAffordanceVariants.container.stateLayer,
			cursor = cursor,
			tag = actionAffordanceVariants.container.tag,
			GroupTransparency = if result.isDisabled then Constants.DISABLED_TRANSPARENCY else nil,
			ref = ref,
		}),
		{
			Icon = React.createElement(Icon, {
				name = names[result.action],
				variant = IconVariant.Regular,
				size = actionAffordanceVariants.content.iconSize,
				style = actionAffordanceVariants.content.style,
				testId = `{result.testId}--icon`,
			}),
		}
	)
end

return React.memo(React.forwardRef(ActionAffordance))