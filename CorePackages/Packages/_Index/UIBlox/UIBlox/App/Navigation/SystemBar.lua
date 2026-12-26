local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local t = require(parent4.t)
local Cryo = require(parent4.Cryo)
local Foundation = require(parent4.Foundation)

local StatusIndicator = Foundation.StatusIndicator
local withStyle = require(parent3.Core.Style.withStyle)
local ControlState = require(parent3.Core.Control.Enum.ControlState)
local ImageSetComponent = require(parent3.Core.ImageSet.ImageSetComponent)
local validateImageSetData = require(parent3.Core.ImageSet.Validator.validateImageSetData)
local BadgeVariant = require(parent3.App.Indicator.Enum.BadgeVariant)
local BadgeStates = require(parent3.App.Indicator.Enum.BadgeStates)
local IconSize = require(parent3.App.ImageSet.Enum.IconSize)
local getIconSize = require(parent3.App.ImageSet.getIconSize)

local InteractableList = require(parent3.Core.Control.InteractableList)
local withAnimation = require(parent3.Core.Animation.withAnimation)

local migrateBadgeVariant = require(parent3.Utility.migrateBadgeVariant)

local Placement = require(script.Parent.Enum.Placement)

local v = { frequency = 3 }

local iconSize = getIconSize(IconSize.Medium)

local v2 = iconSize + 8

local v3 = (v2 - iconSize) / 2
local v4 = (v2 - iconSize) / 2
local v5 = v3 + 4
local v6 = v4 - 4

local offset = 12 + (64 - v2) / 2
local offset2 = 4 + (64 - v2)

local SystemBar = Roact.PureComponent:extend("SystemBar")

SystemBar.validateProps = t.strictInterface({
	itemList = t.array(t.strictInterface({
		iconOn = t.optional(validateImageSetData),

		iconOff = t.optional(validateImageSetData),

		iconImageComponent = t.optional(t.union(t.table, t.callback)),

		iconComponent = t.optional(t.union(t.table, t.callback)),

		onActivated = t.callback,

		badgeValue = t.optional(t.union(t.integer, t.string, BadgeStates.isEnumValue)),

		itemSize = t.optional(t.UDim2),

		bottomAligned = t.optional(t.boolean),
	})),

	selection = t.optional(t.integer),

	placement = t.optional(Placement.isEnumValue),

	hidden = t.optional(t.boolean),

	onSafeAreaChanged = t.optional(t.callback),

	size = t.optional(t.UDim2),
	position = t.optional(t.UDim2),
	layoutOrder = t.optional(t.integer),

	layoutPaddingOffset = t.optional(t.UDim),
	firstItemPaddingOffset = t.optional(t.UDim),
	lastItemPaddingOffset = t.optional(t.UDim),

	[Roact.Children] = t.optional(t.any),

	roundCorners = t.optional(t.boolean),

	buttonStroke = t.optional(t.boolean),

	bgTransparency = t.optional(t.integer),

	sortOrder = t.optional(t.enum(Enum.SortOrder)),
	clipsDescendants = t.optional(t.boolean),

	experimentalTabSizePortraitY = t.optional(t.number),
})

SystemBar.defaultProps = {
	placement = Placement.Auto,
	layoutPaddingOffset = UDim.new(0, 0),
	firstItemPaddingOffset = UDim.new(0, 0),
	lastItemPaddingOffset = UDim.new(0, 0),
	clipsDescendants = true,
	experimentalTabSizePortraitY = 48,
}

function SystemBar:isPortrait()
	if self.props.placement == Placement.Left then
		return false
	elseif self.props.placement == Placement.Bottom then
		return true
	end
	return self.state.portrait
end

function SystemBar:renderItem(data, p, selected, layoutOrder)
	assert(
		data.iconOn ~= nil and data.iconOff ~= nil or data.iconImageComponent ~= nil or data.iconComponent ~= nil,
		"items must define either iconOn and iconOff or iconImageComponent or iconComponent"
	)

	local isPressed = p == ControlState.Pressed
	local hovered = isPressed or p == ControlState.Hover

	if data.iconComponent then
		local placement = if self:isPortrait() then Placement.Bottom else Placement.Left

		return Roact.createElement(data.iconComponent, {
			placement = placement,
			hovered = hovered,
			selected = selected,
			pressed = isPressed,
			badgeValue = data.badgeValue,
		}), { LayoutOrder = layoutOrder }
	end

	local v7 = if data.badgeValue
		then data.badgeValue == BadgeStates.isEmpty or (if t.string(data.badgeValue) then true else data.badgeValue > 0)
		else false

	local positionX = v3
	local positionY = v4
	if hovered then
		if self:isPortrait() then
			positionY = v6
		else
			positionX = v5
		end
	end
	return withAnimation({
		positionX = positionX,
		positionY = positionY,
	}, function(p)
		return withStyle(function(p2)
			local theme = p2.Theme
			return Roact.createElement(data.iconImageComponent or ImageSetComponent.Label, {
				Position = UDim2.fromOffset(math.floor(p.positionX + 0.5), math.floor(p.positionY + 0.5)),
				Size = UDim2.fromOffset(iconSize, iconSize),
				BackgroundTransparency = if self.props.buttonStroke then 0.99 else 1,
				Image = selected and data.iconOn or data.iconOff,
				ImageColor3 = theme.IconDefault.Color,
				ImageTransparency = if isPressed then 0.5 else 0,
			}, {
				Badge = v7 and Roact.createElement(StatusIndicator, {
					position = if data.badgeValue == BadgeStates.isEmpty
						then UDim2.fromOffset(22, 2)
						else UDim2.fromOffset(18, -2),
					value = tonumber(data.badgeValue),
					variant = migrateBadgeVariant(BadgeVariant.Default),
					max = if tonumber(data.badgeValue) then 99 else nil,
				}),
				UICorner = self.props.roundCorners
					and Roact.createElement("UICorner", { CornerRadius = UDim.new(0.15, 0) })
					or nil,
				UIStroke = self.props.buttonStroke and Roact.createElement("UIStroke", {
					Color = Color3.new(0.4, 0.4, 0.4),
					Transparency = 0,
					Thickness = 1,
				}) or nil,
			})
		end)
	end, v), { LayoutOrder = layoutOrder }
end

function SystemBar:renderPortrait(p, p2)
	return withAnimation({
		offset = if self.props.hidden then 0 else -self.props.experimentalTabSizePortraitY,
	}, function(p3)
		return Roact.createElement(
			"Frame",
			Cryo.Dictionary.join(p, {
				Position = UDim2.new(0, 0, 1, math.floor(p3.offset + 0.5)),
				Size = UDim2.new(1, 0, 0, self.props.experimentalTabSizePortraitY),
				ZIndex = 99,
			}),
			{
				Layout = Roact.createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
				}),
				InnerFrame = Roact.createElement(
					"Frame",
					{
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
					},
					Cryo.Dictionary.join({
						Constraint = Roact.createElement("UISizeConstraint", {
							MaxSize = Vector2.new(600, self.props.experimentalTabSizePortraitY),
						}),
						Layout = Roact.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							Padding = self.props.layoutPaddingOffset + UDim.new(1 / #self.props.itemList, -v2),
							SortOrder = self.props.sortOrder,
						}, {}),
					}, p2)
				),
			}
		)
	end, v)
end

function SystemBar:renderLandscape(p, p2, flag)
	return withAnimation({
		offset = if self.props.hidden then -64 else 0,
	}, function(p3)
		return Roact.createElement(
			"Frame",
			Cryo.Dictionary.join(p, {
				Position = UDim2.new(0, math.floor(p3.offset + 0.5), 0, 0),
				Size = UDim2.new(0, 64, 1, 0),
				ZIndex = 99,
				BackgroundTransparency = if flag then 1 else nil,
			}),
			Cryo.Dictionary.join({
				Padding = Roact.createElement("UIPadding", {
					PaddingTop = if not flag then self.props.firstItemPaddingOffset + UDim.new(0, offset) else nil,

					PaddingBottom = if flag then self.props.lastItemPaddingOffset + UDim.new(0, offset2) else nil,
				}),

				Layout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = if flag then Enum.VerticalAlignment.Bottom else nil,
					Padding = self.props.layoutPaddingOffset + UDim.new(0, offset2),
					SortOrder = self.props.sortOrder,
				}),
			}, p2)
		)
	end, v)
end

function SystemBar:renderBackground(p, p2)
	if self:isPortrait() then
		return self:renderPortrait(p, p2)
	end
	local filtered = Cryo.List.filter(p2, function(_, key)
		return not self.props.itemList[key].bottomAligned
	end)
	local filtered2 = Cryo.List.filter(p2, function(_, key)
		return self.props.itemList[key].bottomAligned
	end)
	local navBar = self:renderLandscape(p, filtered)
	if #filtered2 > 0 then
		navBar = Roact.createFragment({
			NavBar = navBar,
			BottomAlignedNavBar = self:renderLandscape(p, filtered2, true),
		})
	end
	return navBar
end

function SystemBar:renderSafeArea()
	local udim, udim_2

	if self.props.hidden then
		udim = UDim2.new(0, 0, 0, 0)
		udim_2 = UDim2.new(1, 0, 1, 0)
	elseif self:isPortrait() then
		udim = UDim2.new(0, 0, 0, 0)
		udim_2 = UDim2.new(1, 0, 1, -self.props.experimentalTabSizePortraitY)
	else
		udim = UDim2.new(0, 64, 0, 0)
		udim_2 = UDim2.new(1, -64, 1, 0)
	end
	return Roact.createElement("Frame", {
		Position = udim,
		Size = udim_2,
		BackgroundTransparency = 1,
		[Roact.Change.AbsoluteSize] = self.onSafeAreaEvent,
		[Roact.Change.AbsolutePosition] = self.onSafeAreaEvent,
	}, self.props[Roact.Children])
end

function SystemBar:renderList(p, callback)
	return withStyle(function(p2)
		local theme = p2.Theme
		local mapped = Cryo.List.map(p, function(_, index)
			return callback(index)
		end)
		return Roact.createElement("Frame", {
			Position = self.props.position or UDim2.new(0, 0, 0, 0),
			Size = self.props.size or UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = Color3.new(0, 0, 0),
			ClipsDescendants = self.props.clipsDescendants,
			LayoutOrder = self.props.layoutOrder,
			BackgroundTransparency = self.props.bgTransparency or 1,
			[Roact.Change.AbsoluteSize] = function(guiObject)
				if self.state.portrait and guiObject.AbsoluteSize.X > guiObject.AbsoluteSize.Y then
					self:setState({ portrait = false })
				elseif not self.state.portrait and guiObject.AbsoluteSize.X < guiObject.AbsoluteSize.Y then
					self:setState({ portrait = true })
				end
			end,
		}, {
			NavBar = self:renderBackground({
				BackgroundColor3 = theme.NavigationBar.Color,
				BackgroundTransparency = if self.props.roundCorners then 1 else theme.NavigationBar.Transparency,
				BorderSizePixel = 0,
			}, mapped),
			SafeArea = self:renderSafeArea(),
		}, {
			UICorner = self.props.roundCorners and Roact.createElement("UICorner", {
				CornerRadius = UDim.new(0.15, 0) or nil,
			}) or nil,
		})
	end)
end

function SystemBar:init()
	self:setState({ portrait = true })
	function self.onSelectionChanged(list)
		if #list > 0 then
			local item = self.props.itemList[list[1]]
			if item and item.onActivated then
				item.onActivated()
			end
		end
	end
	function self.onSafeAreaEvent(guiObject)
		if self.props.onSafeAreaChanged then
			self.props.onSafeAreaChanged({
				Position = guiObject.Position,
				AbsolutePosition = guiObject.AbsolutePosition,
				Size = guiObject.Size,
				AbsoluteSize = guiObject.AbsoluteSize,
			})
		end
	end
end

function SystemBar:render()
	local itemList = self.props.itemList
	local selection = self.props.selection
	if selection then
		if itemList[selection] == nil then
			selection = nil
		else
			selection = { selection }
		end
	end
	return Roact.createElement(InteractableList, {
		itemList = itemList,
		selection = selection,
		itemSize = UDim2.fromOffset(v2, v2),

		renderList = function(...)
			return self:renderList(...)
		end,
		renderItem = function(...)
			return self:renderItem(...)
		end,
		sortOrder = self.props.sortOrder,
		onSelectionChanged = self.onSelectionChanged,
	})
end

return SystemBar