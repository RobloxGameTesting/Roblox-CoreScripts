local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Components = script.Parent.Parent.Parent.Components
local DataConsumer = require(Components.DataConsumer)
local HeaderButton = require(Components.HeaderButton)
local CellLabel = require(Components.CellLabel)

local Constants = require(script.Parent.Parent.Parent.Constants)
local GeneralFormatting = Constants.GeneralFormatting
local LineWidth = GeneralFormatting.LineWidth
local LineColor = GeneralFormatting.LineColor

local ActionBindingsFormatting = Constants.ActionBindingsFormatting
local ChartHeaderNames = ActionBindingsFormatting.ChartHeaderNames
local ChartCellWidths = ActionBindingsFormatting.ChartCellWidths
local HeaderFrameHeight = ActionBindingsFormatting.HeaderFrameHeight
local EntryFrameHeight = ActionBindingsFormatting.EntryFrameHeight
local CellPadding = ActionBindingsFormatting.CellPadding
local MinFrameWidth = ActionBindingsFormatting.MinFrameWidth

local sum = 0
for _, chartCellWidth in ipairs(ChartCellWidths) do
	sum += chartCellWidth
end

local udims = {}
local udims2 = {}
local udims3 = {}
local v = -sum / 2
table.insert(udims, UDim2.new(0, CellPadding, 0, 0))
table.insert(udims2, UDim2.new(0.5, v - CellPadding, 0, HeaderFrameHeight))
table.insert(udims3, UDim2.new(0.5, v - CellPadding, 0, EntryFrameHeight))

for _, chartCellWidth in ipairs(ChartCellWidths) do
	table.insert(udims, UDim2.new(0.5, v + CellPadding, 0, 0))
	table.insert(udims2, UDim2.new(0, chartCellWidth - CellPadding, 0, HeaderFrameHeight))
	table.insert(udims3, UDim2.new(0, chartCellWidth - CellPadding, 0, EntryFrameHeight))
	v += chartCellWidth
end

table.insert(udims, UDim2.new(0.5, v + CellPadding, 0, 0))
table.insert(udims2, UDim2.new(0.5, -sum / 2 - CellPadding, 0, HeaderFrameHeight))
table.insert(udims3, UDim2.new(0.5, -sum / 2 - CellPadding, 0, EntryFrameHeight))

local udims4 = {}
for i, udim in ipairs(udims) do
	udims4[i] = UDim2.new(udim.X.Scale, udim.X.Offset - CellPadding, udim.Y.Scale, udim.Y.Offset)
end

local ActionBindingsChart = Roact.Component:extend("ActionBindingsChart")

local function constructHeader(sortfunction, xOffset)
	local children = ({})

	for i, text in ipairs(ChartHeaderNames) do
		children[text] = Roact.createElement(HeaderButton, {
			text = text,
			size = udims2[i],
			pos = udims[i],
			sortfunction = sortfunction,
		})
	end

	children.upperHorizontalLine = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, LineWidth),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundColor3 = LineColor,
		BorderSizePixel = 0,
	})

	children.lowerHorizontalLine = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, LineWidth),
		Position = UDim2.new(0, 0, 1, -LineWidth),
		BackgroundColor3 = LineColor,
		BorderSizePixel = 0,
	})

	for i = 2, #udims4 do
		local text = string.format("VerticalLine_%d", i)
		children[text] = Roact.createElement("Frame", {
			Size = UDim2.new(0, LineWidth, 1, 0),
			Position = udims4[i],
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		})
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(0, xOffset, 0, HeaderFrameHeight),
		BackgroundTransparency = 1,
	}, children)
end

local function constructEntry(actionBindingEntry, xOffset, layoutOrder)
	local name = actionBindingEntry.name
	local actionInfo = actionBindingEntry.actionInfo

	local text = tostring(actionInfo.inputTypes[1])

	local text2 = "Developer"
	if actionInfo.isCore then
		text2 = "Core"
	end

	local children = {}
	for i = 2, #udims4 do
		local text3 = string.format("line_%d", i)
		children[text3] = Roact.createElement("Frame", {
			Size = UDim2.new(0, LineWidth, 1, 0),
			Position = udims4[i],
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		})
	end

	children[name] = Roact.createElement(CellLabel, {
		text = text,
		size = udims3[1],
		pos = udims[1],
	})

	children.priorityLevel = Roact.createElement(CellLabel, {
		text = actionInfo.priorityLevel,
		size = udims3[2],
		pos = udims[2],
	})

	children.isCore = Roact.createElement(CellLabel, {
		text = text2,
		size = udims3[3],
		pos = udims[3],
	})

	children.actionName = Roact.createElement(CellLabel, {
		text = name,
		size = udims3[4],
		pos = udims[4],
	})

	children.inputTypes = Roact.createElement(CellLabel, {
		text = text,
		size = udims3[5],
		pos = udims[5],
	})

	children.lowerHorizontalLine = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, LineWidth),
		Position = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = LineColor,
		BorderSizePixel = 0,
	})

	return Roact.createElement("Frame", {
		Size = UDim2.new(0, xOffset, 0, EntryFrameHeight),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
	}, children)
end

function ActionBindingsChart:init(p)
	local currentData = p.ActionBindingsData:getCurrentData()

	function self.onSortChanged(sortType)
		local sortType2 = p.ActionBindingsData:getSortType()
		if sortType == sortType2 then
			self:setState({
				reverseSort = not self.state.reverseSort,
			})
		else
			p.ActionBindingsData:setSortType(sortType)
			self:setState({ reverseSort = false })
		end
	end

	function self.onCanvasPosChanged()
		local canvasPosition = self.scrollingRef.current.CanvasPosition
		if self.state.canvasPos ~= canvasPosition then
			self:setState({ canvasPos = canvasPosition })
		end
	end

	self.scrollingRef = Roact.createRef()

	self.state = {
		actionBindingEntries = currentData,
		reverseSort = false,
	}
end

function ActionBindingsChart:willUpdate()
	if self.canvasPosConnector then
		self.canvasPosConnector:Disconnect()
	end
end

function ActionBindingsChart:didUpdate()
	if self.scrollingRef.current then
		local canvasPosition = self.scrollingRef.current:GetPropertyChangedSignal("CanvasPosition")
		self.canvasPosConnector = canvasPosition:Connect(self.onCanvasPosChanged)

		local absoluteSize = self.scrollingRef.current.AbsoluteSize
		local absScrollSize = self.state.absScrollSize
		if absoluteSize.X ~= absScrollSize.X or absoluteSize.Y ~= absScrollSize.Y then
			self:setState({ absScrollSize = absoluteSize })
		end
	end
end

function ActionBindingsChart:didMount()
	self.bindingsUpdated = self.props.ActionBindingsData:Signal():Connect(function(actionBindingEntries)
		self:setState({ actionBindingEntries = actionBindingEntries })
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

function ActionBindingsChart:willUnmount()
	self.bindingsUpdated:Disconnect()
	self.bindingsUpdated = nil
	self.canvasPosConnector:Disconnect()
	self.canvasPosConnector = nil
end

function ActionBindingsChart:render()
	local children = ({})
	local searchTerm = self.props.searchTerm
	local size = self.props.size
	local layoutOrder = self.props.layoutOrder

	local actionBindingEntries = self.state.actionBindingEntries
	local reverseSort = self.state.reverseSort

	local canvasPos = self.state.canvasPos
	local absScrollSize = self.state.absScrollSize
	local xOffset = absScrollSize and math.max(absScrollSize.X, MinFrameWidth) or MinFrameWidth

	children.UIListLayout = Roact.createElement("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	local len = #actionBindingEntries
	local yOffset = 0

	if absScrollSize and canvasPos then
		local yOffset2 = -1
		local sum = 0
		local count = 0

		for i, actionBindingEntry in ipairs(actionBindingEntries) do
			local hasStart = false
			if searchTerm then
				local inputType = tostring(actionBindingEntry.actionInfo.inputTypes[1])
				hasStart = string.find(inputType:lower(), searchTerm:lower()) ~= nil
					or string.find(actionBindingEntry.name:lower(), searchTerm:lower()) ~= nil
			end

			if searchTerm and not hasStart then
				continue
			end
			if yOffset + EntryFrameHeight >= canvasPos.Y then
				if sum < absScrollSize.Y then
					local v = reverseSort and len - i or i
					children[i] = constructEntry(actionBindingEntry, xOffset, v + 1)
				end
				if yOffset2 < 0 then
					yOffset2 = yOffset
				else
					sum += EntryFrameHeight
				end
				count += 1
			end

			yOffset += EntryFrameHeight
		end

		if count == 0 then
			children.NoneFound = Roact.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				Text = "No ActionBindings Found",
				TextColor3 = LineColor,
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			})
		else
			children.WindowingPadding = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, yOffset2),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			})
		end
	end

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = layoutOrder,
	}, {
		Header = constructHeader(self.onSortChanged, xOffset),
		MainChart = Roact.createElement("ScrollingFrame", {
			Position = UDim2.new(0, 0, 0, HeaderFrameHeight),
			Size = UDim2.new(1, 0, 1, -HeaderFrameHeight),
			CanvasSize = UDim2.new(0, xOffset, 0, yOffset),
			ScrollBarThickness = 6,
			BackgroundColor3 = Constants.Color.BaseGray,
			BackgroundTransparency = 1,

			[Roact.Ref] = self.scrollingRef,
		}, children),
	})
end

return DataConsumer(ActionBindingsChart, "ActionBindingsData")