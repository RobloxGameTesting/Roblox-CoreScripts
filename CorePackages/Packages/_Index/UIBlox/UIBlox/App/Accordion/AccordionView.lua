local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local t = require(parent4.t)
local SpringAnimatedItem = require(parent3.Utility.SpringAnimatedItem)

local springOptions = {
	dampingRatio = 1,
	frequency = 3.5,
}

local AccordionView = Roact.PureComponent:extend("AccordionView")

AccordionView.validateProps = t.strictInterface({
	items = t.table,
	itemWidth = t.number,
	itemHeight = t.number,
	renderItem = t.callback,

	placeholderColor = t.Color3,
	placeholderBaseTransparency = t.number,

	collapseButtonSize = t.number,
	renderCollapseButton = t.callback,

	LayoutOrder = t.optional(t.integer),
	maxItemsInCompactView = t.numberPositive,

	onExpand = t.optional(t.callback),

	onCollapse = t.optional(t.callback),
})

AccordionView.defaultProps = { maxItemsInCompactView = 3 }

function AccordionView:init()
	self.state = {
		expanded = false,
		isExpandButtonPressed = false,
	}

	function self.onExpandButtonActivated()
		if self.props.onExpand then
			self.props.onExpand()
		end
		self:setState({ expanded = true, isExpandButtonPressed = false })
	end

	function self.onCollapseButtonActivated()
		if self.props.onCollapse then
			self.props.onCollapse()
		end
		self:setState({ expanded = false })
	end

	function self.onExpandButtonInputBegan(_, input)
		if
			input.UserInputState == Enum.UserInputState.Begin
			and (
				input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
			)
		then
			self:setState({ isExpandButtonPressed = true })
		end
	end

	function self.onExpandButtonInputEnded()
		if self.state.isExpandButtonPressed then
			self:setState({ isExpandButtonPressed = false })
		end
	end

	self.rootFrameRef = Roact.createRef()

	function self.onListLayoutAbsoluteContentSizeChanged(p)
		if self.rootFrameRef.current then
			local itemWidth = self.props.itemWidth
			local compactTotalHeight = self:getCompactTotalHeight()

			self.rootFrameRef.current.Size = UDim2.new(
				0,
				itemWidth,
				0,
				math.max(p.AbsoluteContentSize.Y, compactTotalHeight)
			)
		end
	end
end

function AccordionView:getCompactTotalHeight()
	local items = self.props.items
	local itemHeight = self.props.itemHeight
	local maxItemsInCompactView = self.props.maxItemsInCompactView
	local len = #items

	if len == 0 then
		return 0
	end
	return itemHeight + (math.min(maxItemsInCompactView, len) - 1) * 10
end

function AccordionView:getLayoutInfo()
	local items = self.props.items
	local itemWidth = self.props.itemWidth
	local itemHeight = self.props.itemHeight
	local placeholderBaseTransparency = self.props.placeholderBaseTransparency
	local maxItemsInCompactView = self.props.maxItemsInCompactView
	local expanded = self.state.expanded

	local layoutInfo = {}
	local len = #items
	local min = math.min(maxItemsInCompactView, len)

	local v = 0
	if min > 1 then
		v = (1 - placeholderBaseTransparency) / (min - 1)
	end

	for i = 1, len do
		if expanded or i == 1 then
			layoutInfo[i] = {
				width = itemWidth,
				height = itemHeight,
				placeholderTransparency = 1,
				itemTransparency = 0,
			}
		elseif i <= maxItemsInCompactView then
			layoutInfo[i] = {
				width = itemWidth - (i - 1) * 20,
				height = 10,
				placeholderTransparency = placeholderBaseTransparency + v * (i - 2),
				itemTransparency = 1,
			}
		else
			layoutInfo[i] = {
				width = itemWidth - (i - 1) * 20,
				height = 0,
				placeholderTransparency = 1,
				itemTransparency = 1,
			}
		end
	end

	return layoutInfo
end

function AccordionView:render()
	local items = self.props.items
	local len = #items

	if len == 0 then
		return nil
	end

	local layoutOrder = self.props.LayoutOrder
	local itemWidth = self.props.itemWidth
	local renderItem = self.props.renderItem
	local placeholderColor = self.props.placeholderColor
	local collapseButtonSize = self.props.collapseButtonSize
	local renderCollapseButton = self.props.renderCollapseButton

	local expanded = self.state.expanded
	local isExpandButtonPressed = self.state.isExpandButtonPressed

	local layoutInfo = self:getLayoutInfo()

	local children = {
		Layout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, if expanded then 10 else 0),
			[Roact.Change.AbsoluteContentSize] = self.onListLayoutAbsoluteContentSizeChanged,
		}),
		Scaler = Roact.createElement(SpringAnimatedItem.AnimatedUIScale, {
			springOptions = springOptions,
			animatedValues = {
				scale = if isExpandButtonPressed then 0.9 else 1,
			},
			mapValuesToProps = function(props)
				return { Scale = props.scale }
			end,
		}),
		CollapseButton = Roact.createElement(SpringAnimatedItem.AnimatedFrame, {
			springOptions = springOptions,
			animatedValues = {
				sizeOffsetY = expanded and collapseButtonSize + 1 or 0,
			},
			mapValuesToProps = function(props)
				return {
					Size = UDim2.new(0, collapseButtonSize, 0, props.sizeOffsetY),
				}
			end,
			regularProps = {
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				[Roact.Children] = {
					ButtonMoveContainer = Roact.createElement(SpringAnimatedItem.AnimatedFrame, {
						springOptions = springOptions,
						animatedValues = {
							positionOffsetY = if expanded then 0 else collapseButtonSize / 2,
						},
						mapValuesToProps = function(props)
							return {
								Position = UDim2.new(0, 0, 0, props.positionOffsetY),
							}
						end,
						regularProps = {
							Size = UDim2.new(0, collapseButtonSize, 0, collapseButtonSize),
							BackgroundTransparency = 1,
							[Roact.Children] = {
								Button = renderCollapseButton(self.onCollapseButtonActivated),
							},
						},
					}),
				},
			},
		}),
	}

	for i, _ in ipairs(items) do
		local entry = layoutInfo[i]

		children["Item" .. tostring(i)] = Roact.createElement(SpringAnimatedItem.AnimatedFrame, {
			springOptions = springOptions,
			animatedValues = {
				width = entry.width,
				height = entry.height,
			},
			mapValuesToProps = function(props)
				return {
					Size = UDim2.new(0, props.width, 0, props.height),
				}
			end,
			regularProps = {
				Size = UDim2.new(1, 0, 0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = i + 1,
				ZIndex = len + 1 - i,
				ClipsDescendants = true,
				[Roact.Children] = {
					Item = renderItem(items[i], entry.itemTransparency, springOptions),
					Placeholder = Roact.createElement(SpringAnimatedItem.AnimatedFrame, {
						key = "Placeholder",
						springOptions = springOptions,
						animatedValues = { transparency = entry.placeholderTransparency },
						mapValuesToProps = function(props)
							return { BackgroundTransparency = props.transparency }
						end,
						regularProps = {
							Size = UDim2.new(1, 0, 1, 0),
							BackgroundColor3 = placeholderColor,
							BorderSizePixel = 0,
						},
					}),
				},
			},
		})
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(0, itemWidth, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = layoutOrder,
		[Roact.Ref] = self.rootFrameRef,
	}, {
		ContentFrame = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
		}, children),
		ClickToExpandButton = len > 1 and not expanded and Roact.createElement("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = len + 1,
			Text = "",
			[Roact.Event.Activated] = self.onExpandButtonActivated,
			[Roact.Event.InputBegan] = self.onExpandButtonInputBegan,
			[Roact.Event.InputEnded] = self.onExpandButtonInputEnded,
		}),
	})
end

return AccordionView