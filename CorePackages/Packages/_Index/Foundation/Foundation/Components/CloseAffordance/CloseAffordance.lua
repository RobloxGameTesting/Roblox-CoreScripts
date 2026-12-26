local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Icon = require(Foundation.Components.Icon)
local React = require(parent.React)

local InputSize = require(Foundation.Enums.InputSize)

local IconVariant = BuilderIcons.IconVariant

local IconSize = require(Foundation.Enums.IconSize)

local CloseAffordanceVariant = require(Foundation.Enums.CloseAffordanceVariant)

local Radius = require(Foundation.Enums.Radius)

local useTokens = require(Foundation.Providers.Style.useTokens)
local usePresentationContext = require(Foundation.Providers.Style.PresentationContext).usePresentationContext
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local Constants = require(Foundation.Constants)

local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local useCloseAffordanceVariants = require(script.Parent.useCloseAffordanceVariants)

local v = {
	isDisabled = false,
	size = InputSize.Medium,
	variant = CloseAffordanceVariant.OverMedia,
	isCircular = false,
	hasPadding = true,
	testId = "--foundation-close-affordance",
}

local function CloseAffordance(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local presentationContext = usePresentationContext()

	local closeAffordanceVariants = useCloseAffordanceVariants(
		tokens,
		result.size,
		result.variant,
		presentationContext.colorNamespace,
		result.hasPadding,
		result.isCircular
	)
	local udim = UDim.new(0, closeAffordanceVariants.container.radius)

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
			Size = closeAffordanceVariants.container.size,
			onActivated = result.onActivated,
			selection = {
				Selectable = not result.isDisabled and result.Selectable,
				NextSelectionUp = result.NextSelectionUp,
				NextSelectionDown = result.NextSelectionDown,
				NextSelectionLeft = result.NextSelectionLeft,
				NextSelectionRight = result.NextSelectionRight,
			},
			isDisabled = result.isDisabled,
			padding = closeAffordanceVariants.container.padding,
			cornerRadius = udim,
			stateLayer = closeAffordanceVariants.container.stateLayer,
			cursor = cursor,
			tag = closeAffordanceVariants.container.tag,
			GroupTransparency = if result.isDisabled then Constants.DISABLED_TRANSPARENCY else nil,
			ref = ref,
		}),
		{
			Icon = React.createElement(Icon, {
				name = BuilderIcons.Icon.X,
				variant = IconVariant.Regular,
				size = closeAffordanceVariants.content.iconSize,
				style = closeAffordanceVariants.content.style,
			}),
		}
	)
end

return React.memo(React.forwardRef(CloseAffordance))