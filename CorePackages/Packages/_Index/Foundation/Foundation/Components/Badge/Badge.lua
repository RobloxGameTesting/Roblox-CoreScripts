local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BuilderIcons = require(parent.BuilderIcons)
local uiblox = BuilderIcons.Migration.uiblox
local IconVariant = BuilderIcons.IconVariant

local Icon = require(Foundation.Components.Icon)
local Image = require(Foundation.Components.Image)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local getIconScale = require(Foundation.Utility.getIconScale)
local iconMigrationUtils = require(Foundation.Utility.iconMigrationUtils)
local useBadgeVariants = require(script.Parent.useBadgeVariants)
local useIconSize = require(Foundation.Utility.useIconSize)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)
local isMigrated = iconMigrationUtils.isMigrated
local isBuilderOrMigratedIcon = iconMigrationUtils.isBuilderOrMigratedIcon
local useScaledValue = require(Foundation.Utility.useScaledValue)

local BadgeVariant = require(Foundation.Enums.BadgeVariant)

local BadgeShape = require(Foundation.Enums.BadgeShape)

local BadgeSize = require(Foundation.Enums.BadgeSize)

local IconSize = require(Foundation.Enums.IconSize)

local IconPosition = require(Foundation.Enums.IconPosition)

local v = {
	variant = BadgeVariant.Contrast,
	shape = BadgeShape.Pill,
	size = BadgeSize.Small,
	testId = "--foundation-badge",
}

local variants = {
	[BadgeVariant.Primary] = BadgeVariant.Contrast,
	[BadgeVariant.Secondary] = BadgeVariant.Standard,
	[BadgeVariant.Neutral] = BadgeVariant.Standard,
}

local function Badge(p, ref)
	local result = withDefaults(p, v)
	local variant = variants[result.variant] or result.variant
	local scaledValue = useScaledValue(200)

	local tokens = useTokens()

	local result2 = React.useMemo(function()
		if typeof(result.icon) == "string" then
			return {
				name = result.icon,
				position = IconPosition.Left,
			}
		end
		return result.icon
	end, { result.icon })

	local hasText = result.text ~= nil and #result.text > 0
	local badgeVariants = useBadgeVariants(
		tokens,
		variant,
		result.shape,
		result.size,
		if result2 then result2.position else nil
	)

	local size = badgeVariants.icon.size
	local size2 = useIconSize(size, true)

	local icon
	if result2 ~= nil then
		local layoutOrder = if result2.position == IconPosition.Left then 1 else 3
		if isBuilderOrMigratedIcon(result2.name) then
			icon = React.createElement(Icon, {
				name = if isMigrated(result2.name) then uiblox[result2.name].name else result2.name,
				variant = if isMigrated(result2.name)
					then uiblox[result2.name].variant
					else result2.variant or IconVariant.Filled,
				size = size,
				style = badgeVariants.icon.style,
				LayoutOrder = layoutOrder,
				testId = `{result.testId}--icon`,
			})
		else
			local iconScale, scale = getIconScale(result2.name, size)
			if iconScale then
				icon = React.createElement(
					View,
					{ Size = size2 },
					React.createElement(Image, {
						Image = result2.name,
						Size = UDim2.fromOffset(iconScale.X, iconScale.Y),
						imageStyle = badgeVariants.icon.style,
						scale = scale,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						LayoutOrder = layoutOrder,
						testId = `{result.testId}--icon`,
					})
				)
			end
		end
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			backgroundStyle = badgeVariants.container.backgroundStyle,
			stroke = badgeVariants.container.stroke,
			tag = badgeVariants.container.tag,
			ref = ref,
		}),
		{
			Icon = icon,
			Text = if hasText
				then React.createElement(Text, {
					Text = result.text,
					textStyle = badgeVariants.content.style,
					RichText = true,
					LayoutOrder = 2,
					tag = badgeVariants.text.tag,
					testId = `{result.testId}--text`,
					sizeConstraint = {
						MaxSize = Vector2.new(scaledValue, math.huge),
					},
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(Badge))