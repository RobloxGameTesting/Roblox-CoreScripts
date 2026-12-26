local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Components = script.Parent.Parent.Parent.Components
local DataConsumer = require(Components.DataConsumer)
local HeaderButton = require(Components.HeaderButton)
local CellLabel = require(Components.CellLabel)
local BannerButton = require(Components.BannerButton)
local LineGraph = require(Components.LineGraph)

local Constants = require(script.Parent.Parent.Parent.Constants)
local LineWidth = Constants.GeneralFormatting.LineWidth
local LineColor = Constants.GeneralFormatting.LineColor
local ChartHeaderNames = Constants.ServerJobsFormatting.ChartHeaderNames
local ValueCellWidth = Constants.ServerJobsFormatting.ValueCellWidth
local EntryFrameHeight = Constants.ServerJobsFormatting.EntryFrameHeight
local HeaderFrameHeight = Constants.ServerJobsFormatting.HeaderFrameHeight
local CellPadding = Constants.ServerJobsFormatting.CellPadding
local MinFrameWidth = Constants.ServerJobsFormatting.MinFrameWidth

local LineGraphHeight = Constants.GeneralFormatting.LineGraphHeight

local convertTimeStamp = require(script.Parent.Parent.Parent.Util.convertTimeStamp)

local stringFormatYs = {
	function(p)
		return p and string.format("%.4f%%", p) or ""
	end,
	function(p)
		return p and string.format("%.4f/s", p) or ""
	end,
	function(p)
		return p and string.format("%.4fms", p) or ""
	end,
}

local NoResultSearchStr = Constants.GeneralFormatting.NoResultSearchStr

local xScale = 0
local udims = {}
local udims2 = {}
local udims3 = {}

local yOffset = EntryFrameHeight - LineWidth

for _, xScale2 in ipairs(ValueCellWidth) do
	table.insert(udims, UDim2.new(xScale, CellPadding, 0, 0))
	table.insert(udims2, UDim2.new(xScale2, -CellPadding, 0, HeaderFrameHeight))
	table.insert(udims3, UDim2.new(xScale2, -CellPadding, 0, yOffset))
	xScale += xScale2
end

local udims4 = {}
for i, udim in ipairs(udims) do
	udims4[i] = UDim2.new(udim.X.Scale, udim.X.Offset - CellPadding, udim.Y.Scale, udim.Y.Offset)
end

local ServerJobsChart = Roact.Component:extend("ServerJobsChart")

local function getX(p)
	return p.time
end

local function getDutyCycle(p)
	return p.data[1]
end

local function getStepsPerSec(p)
	return p.data[2]
end

local function getStepTime(p)
	return p.data[3]
end

function ServerJobsChart:init(p)
	local currentData = p.ServerJobsData:getCurrentData()

	function self.getOnButtonPress(expandIndex)
		return function(_, _)
			self:setState({
				expandIndex = self.state.expandIndex ~= expandIndex and expandIndex,
			})
		end
	end

	function self.onSortChanged(sortType)
		local serverJobsDataSortType = p.ServerJobsData:getSortType()
		if sortType == serverJobsDataSortType then
			self:setState({
				reverseSort = not self.state.reverseSort,
			})
		else
			p.ServerJobsData:setSortType(sortType)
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
		serverJobsList = currentData,
		reverseSort = false,
		expandIndex = nil,
	}
end

function ServerJobsChart:willUpdate()
	if self.canvasPosConnector then
		self.canvasPosConnector:Disconnect()
	end
end

function ServerJobsChart:didUpdate()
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

function ServerJobsChart:didMount()
	self.statsConnector = self.props.ServerJobsData:Signal():Connect(function(serverJobsList)
		self:setState({ serverJobsList = serverJobsList })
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

function ServerJobsChart:willUnmount()
	self.statsConnector:Disconnect()
	self.statsConnector = nil
	if self.canvasPosConnector then
		self.canvasPosConnector:Disconnect()
		self.canvasPosConnector = nil
	end
end

function ServerJobsChart:render()
	local children = ({})
	local searchTerm = self.props.searchTerm
	local size = self.props.size
	local layoutOrder = self.props.layoutOrder

	local serverJobsList = self.state.serverJobsList
	local reverseSort = self.state.reverseSort
	local expandIndex = self.state.expandIndex
	local canvasPos = self.state.canvasPos
	local absScrollSize = self.state.absScrollSize

	local xOffset = absScrollSize and math.max(absScrollSize.X, MinFrameWidth) or MinFrameWidth

	local len = #serverJobsList

	if len == 0 then
		return Roact.createElement("TextLabel", {
			Size = size,
			Position = UDim2.new(0, 0, 0, 0),
			Text = "Awaiting Server Jobs Information",
			TextColor3 = Constants.Color.Text,
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
		})
	end

	local yOffset = 0
	if absScrollSize then
		local yOffset2 = -1
		local sum = 0

		for i, serverJob in pairs(serverJobsList) do
			local name = serverJob.name
			if not searchTerm or string.find(name:lower(), searchTerm:lower()) ~= nil then
				local dataStats = serverJob.dataStats
				local back = dataStats.dataSet:back()

				local isExpanded = expandIndex == name
				local yOffset3 = isExpanded and EntryFrameHeight + 3 * LineGraphHeight / 2 + CellPadding * 4
					or EntryFrameHeight

				if yOffset + yOffset3 >= canvasPos.Y then
					if sum < absScrollSize.Y then
						local v = reverseSort and len - i or i

						local children2 = {}
						children2[name] = Roact.createElement(CellLabel, {
							text = name,
							size = udims2[1],
							pos = udims[1],
						})

						for j, v2 in pairs(back.data) do
							children2[ChartHeaderNames[j]] = Roact.createElement(CellLabel, {
								text = stringFormatYs[j](v2),
								size = udims2[j + 1],
								pos = udims[j + 1],
							})
						end

						for j = 2, #udims4 do
							local text = string.format("VerticalLine_%d", j)
							children2[text] = Roact.createElement("Frame", {
								Size = UDim2.new(0, LineWidth, 1, 0),
								Position = udims4[j],
								BackgroundColor3 = LineColor,
								BorderSizePixel = 0,
							})
						end

						children2.lowerHorizontalLine = Roact.createElement("Frame", {
							Size = UDim2.new(1, 0, 0, LineWidth),
							Position = UDim2.new(0, 0, 1, 0),
							BackgroundColor3 = LineColor,
							BorderSizePixel = 0,
						})

						children[name] = Roact.createElement("Frame", {
							Size = UDim2.new(0, xOffset, 0, yOffset3),
							BackgroundTransparency = 1,

							LayoutOrder = v + 1,
						}, {
							Button = Roact.createElement(BannerButton, {
								size = UDim2.new(1, 0, 0, EntryFrameHeight),
								pos = UDim2.new(),
								isExpanded = isExpanded,
								onButtonPress = self.getOnButtonPress(name),
							}, children2),

							DutyCycleGraph = isExpanded and Roact.createElement(LineGraph, {
								pos = UDim2.new(0, 0, 0, EntryFrameHeight + CellPadding),
								size = UDim2.new(0, xOffset, 0, LineGraphHeight / 2),
								graphData = dataStats.dataSet,
								maxY = dataStats.max[1],
								minY = dataStats.min[1],

								getX = getX,
								getY = getDutyCycle,
								stringFormatX = convertTimeStamp,
								stringFormatY = stringFormatYs[1],
								axisLabelX = "Timestamp",

								axisLabelY = name .. " " .. ChartHeaderNames[2],
							}),

							StepsPerSecGraph = isExpanded and Roact.createElement(LineGraph, {
								pos = UDim2.new(0, 0, 0, EntryFrameHeight + LineGraphHeight / 2 + CellPadding * 2),
								size = UDim2.new(0, xOffset, 0, LineGraphHeight / 2),
								graphData = dataStats.dataSet,
								maxY = dataStats.max[2],
								minY = dataStats.min[2],

								getX = getX,
								getY = getStepsPerSec,
								stringFormatX = convertTimeStamp,
								stringFormatY = stringFormatYs[2],
								axisLabelX = "Timestamp",

								axisLabelY = name .. " " .. ChartHeaderNames[3],
							}),

							StepTimeGraph = isExpanded and Roact.createElement(LineGraph, {
								pos = UDim2.new(0, 0, 0, EntryFrameHeight + LineGraphHeight + CellPadding * 3),
								size = UDim2.new(0, xOffset, 0, LineGraphHeight / 2),
								graphData = dataStats.dataSet,
								maxY = dataStats.max[3],
								minY = dataStats.min[3],

								getX = getX,
								getY = getStepTime,
								stringFormatX = convertTimeStamp,
								stringFormatY = stringFormatYs[3],
								axisLabelX = "Timestamp",

								axisLabelY = name .. " " .. ChartHeaderNames[4],
							}),
						})
					end
					if yOffset2 < 0 then
						yOffset2 = yOffset
					else
						sum += yOffset3
					end
				end
				yOffset += yOffset3
			end
		end

		if yOffset2 == -1 then
			local text = string.format(NoResultSearchStr, searchTerm)
			children.emptyResult = Roact.createElement("TextLabel", {
				Size = size,
				Text = text,
				TextColor3 = Constants.Color.Text,
				BackgroundTransparency = 1,
			})
		else
			children.WindowingPadding = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, yOffset2),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			})
		end
	end

	local children2 = ({})
	for i = 1, #ChartHeaderNames do
		children2[ChartHeaderNames[i]] = Roact.createElement(HeaderButton, {
			text = ChartHeaderNames[i],
			size = udims2[i],
			pos = udims[i],
			sortfunction = self.onSortChanged,
		})
	end

	children2.upperHorizontalLine = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, LineWidth),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundColor3 = LineColor,
		BorderSizePixel = 0,
	})

	children2.lowerHorizontalLine = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, LineWidth),
		Position = UDim2.new(0, 0, 1, -LineWidth),
		BackgroundColor3 = LineColor,
		BorderSizePixel = 0,
	})

	for i = 2, #udims4 do
		local text = string.format("VerticalLine_%d", i)
		children2[text] = Roact.createElement("Frame", {
			Size = UDim2.new(0, LineWidth, 1, 0),
			Position = udims4[i],
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		})
	end

	children.UIListLayout = Roact.createElement("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = layoutOrder,
	}, {
		Header = Roact.createElement("Frame", {
			Size = UDim2.new(0, xOffset, 0, HeaderFrameHeight),
			BackgroundTransparency = 1,
		}, children2),

		MainChart = Roact.createElement("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, -HeaderFrameHeight),
			Position = UDim2.new(0, 0, 0, HeaderFrameHeight),
			BackgroundTransparency = 1,
			VerticalScrollBarInset = 1,
			ScrollBarThickness = 5,
			CanvasSize = UDim2.new(0, xOffset, 0, yOffset),

			[Roact.Ref] = self.scrollingRef,
		}, children),
	})
end

return DataConsumer(ServerJobsChart, "ServerJobsData")