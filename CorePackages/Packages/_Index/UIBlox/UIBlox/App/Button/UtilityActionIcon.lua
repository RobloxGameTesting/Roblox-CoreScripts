local CoreGui = game:GetService("CoreGui")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local React = require(parent4.React)
local Cryo = require(parent4.Cryo)
local Foundation = require(parent4.Foundation)

local Label = require(parent3.Core.ImageSet.ImageSetComponent).Label
local useStyle = require(parent3.Core.Style.useStyle)
local ImagesTypes = require(parent3.App.ImageSet.ImagesTypes)
local StyleTypes = require(parent3.App.Style.StyleTypes)
local withHoverTooltip = require(parent3.App.Dialog.TooltipV2.Controllers).withHoverTooltip
local TooltipOrientation = require(parent3.App.Dialog.Tooltip.Enum.TooltipOrientation)
local StateLayer = require(parent3.Core.Control.StateLayer)
local BadgeVariant = require(parent3.App.Indicator.Enum.BadgeVariant)

local migrateBadgeVariant = require(parent3.Utility.migrateBadgeVariant)

local StatusIndicator = Foundation.StatusIndicator

local v = {
	badgeVariant = BadgeVariant.Alert,
	tooltipTarget = CoreGui,
	disableOutset = false,
	onMedia = false,
}

local function UtilityActionIcon(p, ref)
	local joined = Cryo.Dictionary.join(v, p)
	local anchorPoint = joined.anchorPoint
	local position = joined.position
	local layoutOrder = joined.layoutOrder
	local icon = joined.icon
	local badgeValue = joined.badgeValue
	local badgeVariant = joined.badgeVariant
	local tooltipText = joined.tooltipText
	local tooltipTarget = joined.tooltipTarget
	local disableOutset = joined.disableOutset
	local onMedia = joined.onMedia
	local onActivated = joined.onActivated

	local style = useStyle()
	local tokens = style.Tokens

	local size_1000 = tokens.Size.Size_1000
	local size_900 = tokens.Size.Size_900
	local v2 = if onMedia then tokens.Color.Extended.White.White_100 else tokens.Color.Content.Emphasis
	local v3 = if joined.iconColor then joined.iconColor else v2
	local stateStyle = onMedia and "Darken" or "Standard"
	local vector2 = Vector2.new(0, 1)
	local udim = UDim2.new(0.5, tokens.Size.Size_50, 0.5, -tokens.Size.Size_50)

	local outset = React.useMemo(function()
		if disableOutset then
			return nil
		end
		return {
			top = UDim.new(0, tokens.Size.Size_100),
			right = UDim.new(0, tokens.Size.Size_100),
			bottom = UDim.new(0, tokens.Size.Size_100),
			left = UDim.new(0, tokens.Size.Size_100),
		}
	end, { disableOutset, tokens })

	local udim_2 = React.useMemo(function(): UDim2
		local udim = UDim.new(0, size_1000)
		if outset then
			return UDim2.new(udim + outset.left + outset.right, udim + outset.top + outset.bottom)
		end
		return UDim2.new(udim, udim)
	end, { size_1000, outset })

	return withHoverTooltip({ bodyText = tooltipText }, {
		disabled = not tooltipText,
		preferredOrientation = TooltipOrientation.Bottom,
		guiTarget = tooltipTarget,
		DEBUG_useTargetDirectly = joined._DEBUG_is_plugin,
		DisplayOrder = 10,
	}, function(p, onStateChanged)
		return React.createElement("Frame", {
			Selectable = false,
			Size = udim_2,
			AnchorPoint = anchorPoint,
			Position = position,
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
			[React.Change.AbsoluteSize] = p,
			[React.Change.AbsolutePosition] = p,
			ref = ref,
		}, {
			Background = if onMedia
				then React.createElement("Frame", {
					Selectable = false,
					Size = UDim2.fromOffset(size_1000, size_1000),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					BorderSizePixel = 0,
					BackgroundColor3 = tokens.Color.Extended.Black.Black_100.Color3,
					BackgroundTransparency = 0.5,
					ZIndex = 1,
				}, {
					UICorner = React.createElement("UICorner", {
						CornerRadius = UDim.new(0, tokens.Radius.Circle),
					}),
				})
				else nil,

			StateLayer = React.createElement(StateLayer, {
				size = UDim2.fromOffset(size_1000, size_1000),
				anchorPoint = Vector2.new(0.5, 0.5),
				position = UDim2.fromScale(0.5, 0.5),
				cornerRadius = UDim.new(0, tokens.Radius.Circle),
				zIndex = 2,
				stateStyle = stateStyle,
				outset = outset,
				onStateChanged = onStateChanged,
				onActivated = onActivated,
			}),
			Icon = React.createElement(
				Label,
				{
					Selectable = false,
					Size = UDim2.fromOffset(size_900, size_900),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Image = icon,
					ImageColor3 = v3.Color3,
					ImageTransparency = v3.Transparency,
					BackgroundTransparency = 1,
					ZIndex = 3,
				},
				{
					UICorner = React.createElement("UICorner", {
						CornerRadius = UDim.new(0, tokens.Radius.Circle),
					}),
					Badge = if badgeValue
						then React.createElement(StatusIndicator, {
							Position = udim,
							AnchorPoint = vector2,
							value = tonumber(badgeValue),
							variant = migrateBadgeVariant(badgeVariant),
							max = if tonumber(badgeValue) then 99 else nil,
						})
						else nil,
				},
				joined.children
			),
		})
	end)
end

return React.forwardRef(UtilityActionIcon)