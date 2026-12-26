local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local core = parent3.Core

local Roact = require(parent4.Roact)
local t = require(parent4.t)
local Cryo = require(parent4.Cryo)
local withStyle = require(parent3.Core.Style.withStyle)
local Otter = require(parent4.Otter)
local Images = require(parent3.App.ImageSet.Images)

local RoactGamepad = require(parent4.RoactGamepad)

local ControlState = require(core.Control.Enum.ControlState)
local SegmentedControlTabName = require(script.Parent.SegmentedControlTabName)
local ImageSetComponent = require(core.ImageSet.ImageSetComponent)
local getContentStyle = require(core.Button.getContentStyle)
local getIconSize = require(parent3.App.ImageSet.getIconSize)
local IconSize = require(parent3.App.ImageSet.Enum.IconSize)
local GetTextSize = require(parent3.Core.Text.GetTextSize)
local GetFontFromFontStyle = require(parent3.Core.Text.GetFontFromFontStyle)

local iconSize = getIconSize(IconSize.Medium)
local options = {
	frequency = 10,
	dampingRatio = 1,
}
local component_assetscircle_17 = Images["component_assets/circle_17"]
local v = { [ControlState.Default] = "BackgroundUIDefault" }
local v2 = { [ControlState.Default] = "Divider" }
local v3 = { [ControlState.Default] = "UIEmphasis" }

local iconStateColorMap = {
	[ControlState.Default] = "SecondaryDefault",
	[ControlState.Hover] = "SecondaryOnHover",
}

local function tabs(list)
	local v, v4 = t.array(t.strictInterface({
		tabName = t.string,

		isDisabled = t.optional(t.boolean),

		icon = t.optional(t.table),
	}))(list)

	if not v then
		return v, v4
	end

	local v5, v6 = t.numberMin(2)(#list)
	if not v5 then
		return v5, v6
	end

	local v7, v8 = t.numberMax(4)(#list)
	if not v7 then
		return v7, v8
	end

	return true
end

local SegmentedControl = Roact.Component:extend("SegmentedControl")

SegmentedControl.validateProps = t.strictInterface({
	tabs = tabs,
	width = t.UDim,

	height = t.optional(t.number),

	maxWidth = t.optional(t.number),

	selectedTabIndex = t.number,

	onTabActivated = t.callback,

	NextSelectionLeft = t.optional(t.table),

	NextSelectionRight = t.optional(t.table),

	NextSelectionUp = t.optional(t.table),

	NextSelectionDown = t.optional(t.table),

	layoutOrder = t.optional(t.number),
})

SegmentedControl.defaultProps = { height = 44 }

function SegmentedControl:init()
	self.rootRef = Roact.createRef()
	self.tabRefs = RoactGamepad.createRefCache()

	self.selectedBackgroundPositionX, self.setSelectedBackgroundPositionX = Roact.createBinding(0)
	self.selectedBackgroundMotor = Otter.createSingleMotor(4)
	self.selectedBackgroundMotor:onStep(function(selectedBackgroundPositionX)
		self.setSelectedBackgroundPositionX(selectedBackgroundPositionX)
	end)

	self:setState({
		tabWidth = 0,
		computedMinFrameWidth = 0,
	})

	function self.onTabActivated(layoutOrder)
		self.props.onTabActivated(layoutOrder)
	end

	function self.setSize(guiObject)
		local max = math.max(guiObject.AbsoluteSize.X, self.state.computedMinFrameWidth)
		local tabWidth = math.floor((max - 8) / #self.props.tabs)
		self.selectedBackgroundMotor:setGoal(
			Otter.spring(4 + tabWidth * (self.props.selectedTabIndex - 1), options)
		)
		self:setState({ tabWidth = tabWidth })
	end
end

function SegmentedControl:render()
	return withStyle(function(p)
		local controlState = self.state.controlState
		local len = #self.props.tabs
		local tab = self.props.tabs[self.props.selectedTabIndex]
		local isDisabled = tab.isDisabled
		local v4 = isDisabled and ControlState.Disabled or controlState
		local contentStyle = getContentStyle(v, controlState, p)
		local contentStyle2 = getContentStyle(v2, controlState, p)

		local contentStyle3 = getContentStyle(v3, v4, p)
		local tabWidth = self.state.tabWidth
		local iconSize2 = if self.props.icon then iconSize else 0

		local height = self.props.height
		local yOffset = self.props.height - 12
		local yOffset2 = self.props.height - 16

		local product = p.Font.Header2.RelativeSize * p.Font.BaseSize
		if self.state.computedMinFrameWidth == 0 then
			local maxX = 0
			for i = 1, len do
				local tabName = self.props.tabs[i].tabName
				maxX = math.max(maxX, GetTextSize(
					tabName,
					product,
					GetFontFromFontStyle(p.Font.Header2),
					Vector2.new(math.huge, math.huge)
				).X)
			end

			local v5 = (iconSize2 + 80) * len + 8
			local v6 = (iconSize2 + (maxX + 8)) * len + 8
			self:setState({
				computedMinFrameWidth =
					if self.props.maxWidth then math.min(v6, self.props.maxWidth) else math.max(v6, v5),
			})
		end

		local children = {}
		for i = 1, len - 1 do
			if i ~= self.props.selectedTabIndex and i ~= self.props.selectedTabIndex - 1 then
				table.insert(
					children,
					i,
					Roact.createElement("Frame", {
						Size = UDim2.fromOffset(1, yOffset2),
						BackgroundTransparency = contentStyle2.Transparency,
						BackgroundColor3 = contentStyle2.Color,
						Position = UDim2.fromOffset(
							4 + tabWidth * i,
							(height - yOffset2) / 2
						),
					})
				)
			end
		end

		return RoactGamepad.withFocusController(function(p)
			local function fn(layoutOrder) -- 3 equivalent calls inferred from this helper
				if layoutOrder > 1 then
					p.moveFocusTo(self.tabRefs[layoutOrder - 1])
				end
			end
			local function fn2(layoutOrder) -- 3 equivalent calls inferred from this helper
				if layoutOrder < len then
					p.moveFocusTo(self.tabRefs[layoutOrder + 1])
				end
			end
			local function fn3()
				p.moveFocusTo(self.rootRef)
			end

			local mapped = Cryo.List.map(self.props.tabs, function(props, layoutOrder)
				return Roact.createElement(RoactGamepad.Focusable.Frame, {
					key = props.tabName,
					LayoutOrder = layoutOrder,
					Size = UDim2.fromOffset(tabWidth, height),
					BackgroundTransparency = 1,
					[Roact.Ref] = self.tabRefs[layoutOrder],
					NextSelectionLeft = layoutOrder > 1 and self.tabRefs[layoutOrder - 1] or nil,
					NextSelectionRight = layoutOrder < len and self.tabRefs[layoutOrder + 1] or nil,
					inputBindings = {
						LeaveA = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonA, fn3),
						LeaveB = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonB, fn3),
						SelectNext1 = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonR1, function()
							fn2(layoutOrder) -- inferred equivalent call
						end),
						SelectPre1 = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonL1, function()
							fn(layoutOrder) -- inferred equivalent call
						end),
						SelectNext2 = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonR2, function()
							fn2(layoutOrder) -- inferred equivalent call
						end),
						SelectPre2 = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonL2, function()
							fn(layoutOrder) -- inferred equivalent call
						end),
						SelectNext3 = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonR3, function()
							fn2(layoutOrder) -- inferred equivalent call
						end),
						SelectPre3 = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonL3, function()
							fn(layoutOrder) -- inferred equivalent call
						end),
					},
				}, {
					Tab = Roact.createElement(SegmentedControlTabName, {
						text = props.tabName,
						onActivated = function()
							self.onTabActivated(layoutOrder)
						end,
						Size = UDim2.fromScale(1, 1),
						isDisabled = props.isDisabled,
						isSelectedStyle = self.props.selectedTabIndex == layoutOrder,
						icon = props.icon,
						iconStateColorMap = iconStateColorMap,
					}),
				})
			end)

			return Roact.createElement("Frame", {
				Size = UDim2.new(self.props.width.Scale, self.props.width.Offset, 0, height),
				BackgroundTransparency = 1,
				[Roact.Change.AbsoluteSize] = self.setSize,
				LayoutOrder = self.props.layoutOrder,
			}, {
				SizeConstraint = Roact.createElement("UISizeConstraint", {
					MinSize = Vector2.new(self.state.computedMinFrameWidth, height),
					MaxSize = Vector2.new(640, height),
				}),

				Background = Roact.createElement(ImageSetComponent.Label, {
					Size = UDim2.new(1, 0, 0, yOffset),
					Position = UDim2.fromOffset(0, (height - yOffset) / 2),
					BackgroundTransparency = 1,
					Image = component_assetscircle_17,
					ImageColor3 = contentStyle.Color,
					ImageTransparency = contentStyle.Transparency,
					LayoutOrder = 1,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(8, 8, 9, 9),
					ZIndex = 1,
				}),

				Dividers = Roact.createElement(RoactGamepad.Focusable.Frame, {
					Size = UDim2.new(1, 0, 0, height),
					Position = UDim2.fromOffset(0, 0),
					BackgroundTransparency = 1,
					ZIndex = 2,
					NextSelectionLeft = self.props.NextSelectionLeft,
					NextSelectionRight = self.props.NextSelectionRight,
					NextSelectionUp = self.props.NextSelectionUp,
					NextSelectionDown = self.props.NextSelectionDown,
					[Roact.Ref] = self.rootRef,
					inputBindings = {
						Enter = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonA, function()
							p.moveFocusTo(self.tabRefs[self.props.selectedTabIndex])
						end),
					},
				}, children),

				SelectedBackground = Roact.createElement(ImageSetComponent.Label, {
					Size = UDim2.fromOffset(tabWidth, yOffset2),
					Position = self.selectedBackgroundPositionX:map(function(xOffset)
						return UDim2.fromOffset(xOffset, (height - yOffset2) / 2)
					end),
					BackgroundTransparency = 1,
					Image = component_assetscircle_17,
					ImageColor3 = contentStyle3.Color,
					ImageTransparency = contentStyle3.Transparency,
					LayoutOrder = 2,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(8, 8, 9, 9),
					ZIndex = 4,
				}),

				TabContainer = Roact.createElement(RoactGamepad.Focusable.Frame, {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0, 0),
					ZIndex = 5,
					defaultChild = self.tabRefs[self.props.selectedTabIndex],
				}, {
					TabLayout = Roact.createElement("UIListLayout", {
						VerticalAlignment = Enum.VerticalAlignment.Center,
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					Roact.createFragment(mapped),
				}),
			})
		end)
	end)
end

function SegmentedControl:didUpdate(p)
	if p.selectedTabIndex ~= self.props.selectedTabIndex then
		self.selectedBackgroundMotor:setGoal(
			Otter.spring(4 + self.state.tabWidth * (self.props.selectedTabIndex - 1), options)
		)
	end
end

return SegmentedControl