local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local core = parent4.Core
local parent5 = parent4.Parent

local Otter = require(parent5.Otter)
local Roact = require(parent5.Roact)
local t = require(parent5.t)
local Cryo = require(parent5.Cryo)
local Foundation = require(parent5.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local BadgeStates = require(parent3.Indicator.Enum.BadgeStates)
local IconSize = require(parent3.ImageSet.Enum.IconSize)
local getIconSize = require(parent3.ImageSet.getIconSize)
local BadgeVariant = require(parent3.Indicator.Enum.BadgeVariant)
local StatusIndicator = Foundation.StatusIndicator

local ControlState = require(core.Control.Enum.ControlState)
local Interactable = require(core.Control.Interactable)
local ImageSetComponent = require(core.ImageSet.ImageSetComponent)
local validateImage = require(core.ImageSet.Validator.validateImage)
local validateColorInfo = require(parent4.Core.Style.Validator.validateColorInfo)
local validateFontInfo = require(parent4.Core.Style.Validator.validateFontInfo)
local validateTypographyInfo = require(parent4.Core.Style.Validator.validateTypographyInfo)

local withStyle = require(parent4.Core.Style.withStyle)
local divideTransparency = require(parent4.Utility.divideTransparency)
local CursorType = require(parent3.SelectionCursor.CursorType)
local useCursorByType = require(parent3.SelectionCursor.useCursorByType)
local GetTextSize = require(parent4.Core.Text.GetTextSize)

local migrateBadgeVariant = require(parent4.Utility.migrateBadgeVariant)

local udim = UDim.new(0, 12)
local udim_2 = UDim.new(0, 8)

local options = {
	frequency = 6,
	dampingRatio = 1,
}

local _ = {
	BACKGROUND = 1,
	HOVER_MASK = 2,
	ICON_AND_TITLE_CONTAINER = 3,
	BADGE_CONTAINER = 4,
	ROUNDED_CORNERS_MASK = 5,
}

local _ = {
	ICON = 1,
	TITLE = 2,
}

local MenuTile = Roact.Component:extend("MenuTile")

MenuTile.defaultProps = {
	size = UDim2.fromScale(1, 1),
	styleProps = {},
}

MenuTile.validateProps = t.strictInterface({
	size = t.optional(t.UDim2),

	position = t.optional(t.UDim2),

	layoutOrder = t.optional(t.number),

	cursor = t.table,

	badgeValue = t.optional(t.union(t.string, t.number, BadgeStates.isEnumValue)),

	badgeVariant = t.optional(BadgeVariant.isEnumValue),

	icon = t.optional(validateImage),

	title = t.string,

	onActivated = t.callback,

	styleProps = t.optional(t.strictInterface({
		iconStyle = t.optional(validateColorInfo),

		iconSize = t.optional(IconSize.isEnumValue),

		titleStyle = t.optional(validateColorInfo),

		titleFont = t.optional(t.union(validateFontInfo, validateTypographyInfo)),
	})),
})

local function withProviders(callback, cursor)
	return withStyle(function(p)
		return callback(p, nil, cursor)
	end)
end

local function getStyleProps(styleProps, p)
	local theme = p.Theme
	local font = p.Font

	local iconSize
	if styleProps.iconSize then
		iconSize = getIconSize(styleProps.iconSize, p)
	else
		iconSize = getIconSize(IconSize.Large)
	end

	return {
		iconStyle = styleProps.iconStyle or theme.IconDefault,
		iconSize = iconSize,
		titleStyle = styleProps.titleStyle or theme.TextDefault,
		titleFont = styleProps.titleFont or font.SubHeader1,
	}
end

function MenuTile:init()
	self.hoverTransparency, self.updateHoverTransparency = Roact.createBinding(1)
	self.hoverTransparencyMotor = Otter.createSingleMotor(1)
	self.hoverTransparencyMotor:onStep(self.updateHoverTransparency)
	self.hoverTransparencyMotor:onComplete(function(p)
		if p == 1 then
			self:setState({ showHoverMask = false })
		end
	end)

	self:setState({
		backgroundTransparency = 0,
		iconTransparency = 0,
		titleTransparency = 0,
		showHoverMask = false,
	})
end

function MenuTile:render()
	local backgroundTransparency = self.state.backgroundTransparency
	local iconTransparency = self.state.iconTransparency
	local titleTransparency = self.state.titleTransparency

	local badgeValue = self.props.badgeValue
	local icon = self.props.icon
	local layoutOrder = self.props.layoutOrder
	local onActivated = self.props.onActivated
	local position = self.props.position
	local size = self.props.size
	local title = self.props.title

	return withProviders(function(p, _, selectionImageObject)
		local theme = p.Theme

		local styleProps = getStyleProps(self.props.styleProps, p)

		local backgroundUIDefault = theme.BackgroundUIDefault
		local backgroundOnHover = theme.BackgroundOnHover

		local iconStyle = styleProps.iconStyle
		local iconSize = styleProps.iconSize

		local titleStyle = styleProps.titleStyle
		local titleFont = styleProps.titleFont
		local textSize
		if titleFont.RelativeSize then
			textSize = titleFont.RelativeSize * p.Font.BaseSize
		else
			textSize = titleFont.FontSize
		end

		local y = GetTextSize(title, textSize, titleFont.Font, Vector2.new(100, textSize)).Y

		local function onStateChanged(_, p)
			if p == ControlState.Hover then
				self:setState({
					backgroundTransparency = backgroundUIDefault.Transparency,
					iconTransparency = iconStyle.Transparency,
					titleTransparency = titleStyle.Transparency,
					showHoverMask = true,
				})
				self.hoverTransparencyMotor:setGoal(Otter.spring(backgroundOnHover.Transparency, options))
			elseif p == ControlState.Default then
				self:setState({
					backgroundTransparency = backgroundUIDefault.Transparency,
					iconTransparency = iconStyle.Transparency,
					titleTransparency = titleStyle.Transparency,
				})
				self.hoverTransparencyMotor:setGoal(Otter.spring(1, options))
			elseif p == ControlState.Pressed then
				self:setState({
					backgroundTransparency = divideTransparency(backgroundUIDefault.Transparency, 2),
					iconTransparency = divideTransparency(iconStyle.Transparency, 2),
					titleTransparency = divideTransparency(titleStyle.Transparency, 2),
					showHoverMask = false,
				})
				self.hoverTransparencyMotor:setGoal(Otter.instant(1))
			end
		end

		return Roact.createElement(Interactable, {
			Size = size,
			Position = position,
			BackgroundTransparency = 1,
			SelectionImageObject = selectionImageObject,
			LayoutOrder = layoutOrder,
			onStateChanged = onStateChanged,
			[Roact.Event.Activated] = onActivated,
		}, {
			MenuTileFrame = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = size,
			}, {
				Background = Roact.createElement("Frame", {
					BackgroundColor3 = backgroundUIDefault.Color,
					BackgroundTransparency = backgroundTransparency,
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 1,
				}, {
					RoundedCornerUI = Roact.createElement("UICorner", {
						CornerRadius = UDim.new(0, 8),
					}),
				}),
				HoverMask = self.state.showHoverMask and Roact.createElement("Frame", {
					BackgroundColor3 = backgroundOnHover.Color,
					BackgroundTransparency = self.hoverTransparency,
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 2,
				}, {
					RoundedCornerUI = Roact.createElement("UICorner", {
						CornerRadius = UDim.new(0, 8),
					}),
				}),
				IconAndTitleContainer = Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 3,
				}, {
					IconAndTitleUIListLayout = Roact.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = udim,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
					IconAndTitleUIPadding = Roact.createElement("UIPadding", {
						PaddingBottom = udim_2,
						PaddingLeft = udim_2,
						PaddingRight = udim_2,
						PaddingTop = udim_2 + UDim.new(0, y),
					}),
					Icon = icon and Roact.createElement(ImageSetComponent.Label, {
						BackgroundTransparency = 1,
						Image = icon,
						ImageColor3 = iconStyle.Color,
						ImageTransparency = iconTransparency,
						LayoutOrder = 1,
						Size = UDim2.fromOffset(iconSize, iconSize),
					}),

					Title = title and Roact.createElement("TextLabel", {
						BackgroundTransparency = 1,
						FontFace = normalizeFontFace(titleFont.Font),
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 0, y * 2),
						Text = title,
						TextColor3 = titleStyle.Color,
						TextSize = textSize,
						TextTransparency = titleTransparency,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextWrapped = true,
						TextYAlignment = Enum.TextYAlignment.Top,
					}),
				}),
				BadgeContainer = badgeValue and Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 4,
				}, {
					BadgeUIListLayout = Roact.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Right,
						Padding = udim,
						VerticalAlignment = Enum.VerticalAlignment.Top,
					}),
					BadgeUIPadding = Roact.createElement("UIPadding", {
						PaddingBottom = udim_2,
						PaddingLeft = udim_2,
						PaddingRight = udim_2,
						PaddingTop = udim_2,
					}),
					Badge = Roact.createElement(StatusIndicator, {
						value = tonumber(badgeValue),
						max = if tonumber(badgeValue) then 99 else nil,
						variant = migrateBadgeVariant(self.props.badgeVariant),
					}),
				}),
			}),
		})
	end, self.props.cursor)
end

function MenuTile:willUnmount()
	if self.hoverTransparencyMotor then
		self.hoverTransparencyMotor:destroy()
	end
end
function MenuTileFunctionalWrapper(props)
	local cursor = useCursorByType(CursorType.RoundedRect)

	return Roact.createElement(
		MenuTile,
		Cryo.Dictionary.join(props, { cursor = cursor })
	)
end

return MenuTileFunctionalWrapper