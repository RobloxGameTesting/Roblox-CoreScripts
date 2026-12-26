local FFlagDevConsoleKeyCollisionFix = require(script.Parent.Flags.FFlagDevConsoleKeyCollisionFix)

local CorePackages = game:GetService("CorePackages")
local TweenService = game:GetService("TweenService")
local Roact = require(CorePackages.Packages.Roact)

local Components = script.Parent.Parent.Parent.Components
local HeaderButton = require(Components.HeaderButton)
local MemoryViewEntry = require(script.Parent.MemoryViewEntry)

local Constants = require(script.Parent.Parent.Parent.Constants)
local LineWidth = Constants.GeneralFormatting.LineWidth
local LineColor = Constants.GeneralFormatting.LineColor

local ChartHeaderNames = Constants.MemoryFormatting.ChartHeaderNames
local HeaderFrameHeight = Constants.GeneralFormatting.HeaderFrameHeight
local ValueCellWidth = Constants.MemoryFormatting.ValueCellWidth
local CellPadding = Constants.MemoryFormatting.CellPadding
local ValuePadding = Constants.MemoryFormatting.ValuePadding

local EntryFrameHeight = Constants.GeneralFormatting.EntryFrameHeight
local LineGraphHeight = Constants.GeneralFormatting.LineGraphHeight

local NoResultSearchStr = Constants.GeneralFormatting.NoResultSearchStr

local tweenInfo = TweenInfo.new(
	0.3,
	Enum.EasingStyle.Back,
	Enum.EasingDirection.Out,
	0,
	false,
	0
)

local MemoryView = Roact.Component:extend("MemoryView")

local function getX(p)
	return p.time
end

local function getY(p)
	return p.data
end

local function formatValueStr(p): string
	return string.format("%.3f", p)
end

function MemoryView:init(p)
	function self.getOnButtonPress(expandIndex, layoutOrder)
		return function(_, _)
			if self.state.expandIndex ~= expandIndex and expandIndex then
				local current = self.scrollingRef.current

				if current then
					local y = (layoutOrder - 2.4) * EntryFrameHeight
					TweenService:Create(current, tweenInfo, { CanvasPosition = Vector2.new(0, y) }):Play()
				end
			end

			self:setState({
				expandIndex = self.state.expandIndex ~= expandIndex and expandIndex,
			})
		end
	end

	function self.onSortChanged(sortType)
		local targetMemoryDataSortType = p.targetMemoryData:getSortType()
		if sortType == targetMemoryDataSortType then
			p.targetMemoryData:setSortType(sortType)
			self:setState({
				reverseSort = not self.state.reverseSort,
			})
		else
			p.targetMemoryData:setSortType(sortType)
			self:setState({ reverseSort = false })
		end
	end

	function self.onCanvasPosChanged()
		local canvasPosition = self.scrollingRef.current.CanvasPosition
		if self.state.canvasPos ~= canvasPosition then
			self:setState({
				absScrollSize = self.scrollingRef.current.AbsoluteSize,
				canvasPos = canvasPosition,
			})
		end
	end

	self.scrollingRef = Roact.createRef()

	self.state = {
		memoryData = p.targetMemoryData:getMemoryData(),
		reverseSort = false,
		expandIndex = false,
	}
end

function MemoryView:willUpdate()
	if self.canvasPosConnector then
		self.canvasPosConnector:Disconnect()
	end
end

function MemoryView:didUpdate()
	if self.scrollingRef.current then
		local canvasPosition = self.scrollingRef.current:GetPropertyChangedSignal("CanvasPosition")
		self.canvasPosConnector = canvasPosition:Connect(self.onCanvasPosChanged)
	end
end

function MemoryView:didMount()
	local treeUpdatedSignal = self.props.targetMemoryData:treeUpdatedSignal()
	self.treeViewItemConnector = treeUpdatedSignal:Connect(function(memoryData)
		self:setState({ memoryData = memoryData })
	end)

	if self.scrollingRef.current then
		local canvasPosition = self.scrollingRef.current:GetPropertyChangedSignal("CanvasPosition")
		self.canvasPosConnector = canvasPosition:Connect(self.onCanvasPosChanged)

		self:setState({
			absScrollSize = self.scrollingRef.current.AbsoluteSize,
			canvasPos = self.scrollingRef.current.CanvasPosition,
		})
	end
end

function MemoryView:willUnmount()
	self.treeViewItemConnector:Disconnect()
end

function MemoryView:appendAdditionTabInformation(children, list, p, depth, state)
	local canvasPosition = self.scrollingRef.current.CanvasPosition
	local absoluteSize = self.scrollingRef.current.AbsoluteSize

	for i, item in ipairs(list) do
		local name = item.name
		local value = item.value
		local text = p .. name
		if FFlagDevConsoleKeyCollisionFix then
			text = if item.id then `{p}_{item.id}` else `{p}_{name}_{i}`
		end
		state.layoutOrder += 1

		if
			state.scrollingFrameHeight + EntryFrameHeight >= canvasPosition.Y
			and state.usedFrameSpace < absoluteSize.Y
		then
			if not FFlagDevConsoleKeyCollisionFix then
				text = p .. name
			end

			children[text] = Roact.createElement(MemoryViewEntry, {
				size = UDim2.new(1, 0, 0, EntryFrameHeight),
				depth = depth,
				name = name,
				showGraph = false,

				value = value,
				formatValueStr = formatValueStr,
				layoutOrder = state.layoutOrder,
			})
			if state.paddingHeight < 0 then
				state.paddingHeight = state.scrollingFrameHeight
			else
				state.usedFrameSpace += EntryFrameHeight
			end
		end

		state.scrollingFrameHeight += EntryFrameHeight

		if item.moreInfo and type(item.moreInfo) == "table" then
			self:appendAdditionTabInformation(children, item.moreInfo, text, depth + 1, state)
		end
	end
end

function MemoryView:recursiveConstructEntries(children, p, depth, state, p2)
	assert(self.scrollingRef.current, "ScrollingFrame not initialized yet")

	local expandIndex = self.state.expandIndex
	local searchTerm = self.props.searchTerm or ""
	local reverseSort = self.state.reverseSort
	local canvasPosition = self.scrollingRef.current.CanvasPosition
	local absoluteSize = self.scrollingRef.current.AbsoluteSize

	local name = p.name

	local v = if p2 then `{p2}/{name}` else name

	local start = string.find(name:lower(), searchTerm:lower())

	if start then
		local v2 = if FFlagDevConsoleKeyCollisionFix then v else name
		local showGraph = expandIndex == v2
		local yOffset = showGraph and EntryFrameHeight + LineGraphHeight or EntryFrameHeight
		state.layoutOrder += 1

		if state.scrollingFrameHeight + yOffset >= canvasPosition.Y and state.usedFrameSpace < absoluteSize.Y then
			children[v2] = Roact.createElement(MemoryViewEntry, {
				size = UDim2.new(1, 0, 0, yOffset),
				depth = depth,
				name = p.name,
				showGraph = showGraph,
				dataStats = p.dataStats,

				onButtonPress = self.getOnButtonPress(v2, state.layoutOrder),
				formatValueStr = formatValueStr,
				getX = getX,
				getY = getY,
				layoutOrder = state.layoutOrder,
			})
			if state.paddingHeight < 0 then
				state.paddingHeight = state.scrollingFrameHeight
			else
				state.usedFrameSpace += yOffset
			end
		end

		state.scrollingFrameHeight += yOffset

		if showGraph and p.dataStats.additionalInfoFunc then
			local additionalInfoFunc = p.dataStats.additionalInfoFunc()
			self:appendAdditionTabInformation(children, additionalInfoFunc, v2, depth + 1, state)
		end
	end

	local sortedChildren = p.dataStats.sortedChildren
	if sortedChildren then
		if reverseSort then
			local len = #sortedChildren
			for i = 1, len do
				self:recursiveConstructEntries(
					children,
					sortedChildren[len - i + 1],
					depth + 1,
					state,
					v
				)
			end
		else
			for _, sortedChild in ipairs(sortedChildren) do
				self:recursiveConstructEntries(children, sortedChild, depth + 1, state, v)
			end
		end
	end
end

function MemoryView:render()
	local children = ({})
	local layoutOrder = self.props.layoutOrder
	local size = self.props.size
	local searchTerm = self.props.searchTerm or ""

	local state = {
		scrollingFrameHeight = 0,
		paddingHeight = -1,
		usedFrameSpace = 0,
		layoutOrder = 1,
	}

	if self.scrollingRef.current then
		for _, v in ipairs(self.state.memoryData) do
			self:recursiveConstructEntries(children, v, 0, state)
		end

		children.UIListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
		})

		children.WindowingPadding = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, state.paddingHeight),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
		})
	end

	if state.layoutOrder == 1 then
		if searchTerm == "" then
			children.noDataMessage = Roact.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
				Text = "Awaiting Memory Stats",
				TextColor3 = Constants.Color.Text,
				BackgroundTransparency = 1,
				LayoutOrder = layoutOrder,
			})
		else
			local text = string.format(NoResultSearchStr, searchTerm)

			children.noDataMessage = Roact.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0, 0, 0, 0),
				Text = text,
				TextColor3 = Constants.Color.Text,
				BackgroundTransparency = 1,
				LayoutOrder = layoutOrder,
			})
		end
	end

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
	}, {
		Header = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, HeaderFrameHeight),
			BackgroundTransparency = 1,
		}, {
			Name = Roact.createElement(HeaderButton, {
				text = ChartHeaderNames[1],
				size = UDim2.new(1 - ValueCellWidth, -ValuePadding - CellPadding, 0, HeaderFrameHeight),
				pos = UDim2.new(0, CellPadding, 0, 0),
				sortfunction = self.onSortChanged,
			}),
			ValueMB = Roact.createElement(HeaderButton, {
				text = ChartHeaderNames[2],
				size = UDim2.new(ValueCellWidth, -CellPadding, 0, HeaderFrameHeight),
				pos = UDim2.new(1 - ValueCellWidth, ValuePadding, 0, 0),
				sortfunction = self.onSortChanged,
			}),
			TopHorizontal = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = LineColor,
				BorderSizePixel = 0,
			}),
			LowerHorizontal = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, LineWidth),
				Position = UDim2.new(0, 0, 1, 0),
				BackgroundColor3 = LineColor,
				BorderSizePixel = 0,
			}),
			vertical = Roact.createElement("Frame", {
				Size = UDim2.new(0, LineWidth, 1, 0),
				Position = UDim2.new(1 - ValueCellWidth, 0, 0, 0),
				BackgroundColor3 = LineColor,
				BorderSizePixel = 0,
			}),
		}),

		Entries = Roact.createElement("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, -HeaderFrameHeight),
			Position = UDim2.new(0, 0, 0, HeaderFrameHeight),
			BackgroundTransparency = 1,
			VerticalScrollBarInset = 1,
			ScrollBarThickness = 5,
			CanvasSize = UDim2.new(1, 0, 0, state.scrollingFrameHeight),

			[Roact.Ref] = self.scrollingRef,
		}, children),
	})
end

return MemoryView