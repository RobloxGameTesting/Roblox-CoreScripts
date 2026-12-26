local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)
local uiblox = BuilderIcons.Migration.uiblox

local InputSize = require(Foundation.Enums.InputSize)

local FillBehavior = require(Foundation.Enums.FillBehavior)

local IconSize = require(Foundation.Enums.IconSize)

local ButtonVariant = require(Foundation.Enums.ButtonVariant)

local ControlState = require(Foundation.Enums.ControlState)

local Radius = require(Foundation.Enums.Radius)

local useTokens = require(Foundation.Providers.Style.useTokens)
local usePresentationContext = require(Foundation.Providers.Style.PresentationContext).usePresentationContext
local getIconScale = require(Foundation.Utility.getIconScale)
local iconMigrationUtils = require(Foundation.Utility.iconMigrationUtils)
local isBuilderIcon = require(Foundation.Utility.isBuilderIcon)
local useIconButtonVariants = require(script.Parent.useIconButtonVariants)
local useIconSize = require(Foundation.Utility.useIconSize)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)
local isMigrated = iconMigrationUtils.isMigrated
local isBuilderOrMigratedIcon = iconMigrationUtils.isBuilderOrMigratedIcon

local devAssert = require(Foundation.Utility.devAssert)

local Constants = require(Foundation.Constants)

local IconButtonIndicator = require(script.Parent.IconButtonIndicator)
local Image = require(Foundation.Components.Image)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local v = {
	isDisabled = false,
	size = InputSize.Medium,
	width = UDim.new(0, 0),
	isCircular = false,
	variant = ButtonVariant.Utility,
	testId = "--foundation-icon-button",
}

local function IconButton(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local presentationContext = usePresentationContext()

	local image = if typeof(result.icon) == "table" then result.icon.name else result.icon
	local variant = if typeof(result.icon) == "table" then result.icon.variant else nil
	local iconScale, scale

	if isBuilderOrMigratedIcon(image) then
		iconScale = nil
		scale = 1
	else
		iconScale, scale = getIconScale(image, result.size)
	end

	local iconButtonVariants = useIconButtonVariants(
		tokens,
		result.size,
		result.variant,
		if presentationContext then presentationContext.colorNamespace else nil
	)

	local size = iconButtonVariants.container.size

	local udim = if result.isCircular
		then UDim.new(0, tokens.Radius.Circle)
		else UDim.new(0, iconButtonVariants.container.radius or tokens.Radius.Large)

	local size2 = useIconSize(result.size, isBuilderIcon(image), true)

	local cursor = React.useMemo(function()
		return {
			radius = udim,
			offset = tokens.Size.Size_150,
			borderWidth = tokens.Stroke.Thicker,
		}
	end, { tokens, udim })

	local isFill = result.fillBehavior == FillBehavior.Fill

	local flag = result.width.Scale ~= 0 or result.width.Offset ~= 0
	local v2 = if isFill then UDim.new(1, 0) elseif flag then result.width else size.X

	devAssert(
		result.indicator == nil or not (isFill or flag),
		"IconButton: indicator is only supported on square buttons; remove width and fillBehavior = Fill."
	)

	local controlState, setControlState = React.useBinding(ControlState.Initialize)

	local createElement = React.createElement

	local onActivated = result.onActivated
	local onStateChanged = if result.indicator then setControlState else nil
	local udim_2 = UDim2.new(v2, UDim.new(0, size.Y.Offset))
	local flexItem

	if result.fillBehavior then
		flexItem = {
			FlexMode = if result.fillBehavior == FillBehavior.Fill then Enum.UIFlexMode.Fill else Enum.UIFlexMode.Shrink,
		}
	else
		flexItem = nil
	end

	local v3 = {
		onActivated = onActivated,
		onStateChanged = onStateChanged,
		Size = udim_2,
		flexItem = flexItem,
		selection = {
			Selectable = not result.isDisabled and result.Selectable,
			NextSelectionUp = result.NextSelectionUp,
			NextSelectionDown = result.NextSelectionDown,
			NextSelectionLeft = result.NextSelectionLeft,
			NextSelectionRight = result.NextSelectionRight,
		},
		isDisabled = result.isDisabled,
		stateLayer = iconButtonVariants.container.stateLayer,
		padding = iconButtonVariants.container.padding,
		cornerRadius = udim,
		backgroundStyle = iconButtonVariants.container.style,
		stroke = iconButtonVariants.container.stroke,
		cursor = cursor,
		GroupTransparency = if result.isDisabled then Constants.DISABLED_TRANSPARENCY else nil,
		ref = ref,
	}

	return createElement(
		View,
		withCommonProps(result, v3),
		{
			Icon = if isBuilderOrMigratedIcon(image)
				then React.createElement(Text, {
					Text = if isMigrated(image) then uiblox[image].name else image,
					fontStyle = {
						Font = BuilderIcons.Font[if isMigrated(image) then uiblox[image].variant else variant or BuilderIcons.IconVariant.Regular],
						FontSize = size2.Y.Offset,
					},
					tag = "position-center-center anchor-center-center",
					Size = size2,
					textStyle = iconButtonVariants.content.style,
					testId = `{result.testId}--icon`,
				})
				else React.createElement(Image, {
					tag = "position-center-center anchor-center-center",
					Image = image,
					Size = if iconScale then UDim2.fromOffset(iconScale.X, iconScale.Y) else size2,

					imageStyle = iconButtonVariants.content.style,
					scale = scale,
					testId = `{result.testId}--image`,
				}),

			Indicator = if result.indicator and not result.isDisabled
				then React.createElement(IconButtonIndicator, {
					indicator = result.indicator,
					buttonSize = result.size,
					buttonVariant = result.variant,
					isCircular = result.isCircular,
					buttonHalfSize = size.Y.Offset / 2,
					buttonRadius = udim.Offset,
					controlState = controlState,
					stateLayerMode = iconButtonVariants.container.stateLayer.mode,
					testId = result.testId,
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(IconButton))