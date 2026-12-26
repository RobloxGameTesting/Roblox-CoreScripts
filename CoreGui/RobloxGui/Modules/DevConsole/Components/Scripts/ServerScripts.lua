local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Components = script.Parent.Parent.Parent.Components
local DataConsumer = require(script.Parent.Parent.Parent.Components.DataConsumer)
local HeaderButton = require(Components.HeaderButton)

local ServerScriptsEntry = require(script.Parent.ServerScriptsEntry)

local Constants = require(script.Parent.Parent.Parent.Constants)
local LineWidth = Constants.GeneralFormatting.LineWidth
local LineColor = Constants.GeneralFormatting.LineColor
local ChartCellWidths = Constants.ServerScriptsFormatting.ChartCellWidths
local ChartHeaderNames = Constants.ServerScriptsFormatting.ChartHeaderNames
local HeaderFrameHeight = Constants.ServerScriptsFormatting.HeaderFrameHeight
local EntryFrameHeight = Constants.ServerScriptsFormatting.EntryFrameHeight
local CellPadding = Constants.ServerScriptsFormatting.CellPadding

local LineGraphHeight = Constants.GeneralFormatting.LineGraphHeight

local NoResultSearchStr = Constants.GeneralFormatting.NoResultSearchStr

local cellOffset = {}
local udims = {}
local entryCellSize = {}

local xScale = 0

for _, xScale2 in ipairs(ChartCellWidths) do
	table.insert(cellOffset, UDim2.new(xScale, CellPadding, 0, 0))
	table.insert(udims, UDim2.new(xScale2, -CellPadding, 0, HeaderFrameHeight))
	table.insert(entryCellSize, UDim2.new(xScale2, -CellPadding, 0, EntryFrameHeight))
	xScale += xScale2
end

local verticalOffsets = {}
for i, vector in ipairs(cellOffset) do
	verticalOffsets[i] = UDim2.new(vector.X.Scale, vector.X.Offset - CellPadding, vector.Y.Scale, vector.Y.Offset)
end

local ServerScripts = Roact.Component:extend("ServerScripts")

local function constructHeader(sortfunction)
	local children = ({})

	for i = 1, #ChartHeaderNames do
		children[ChartHeaderNames[i]] = Roact.createElement(HeaderButton, {
			text = ChartHeaderNames[i],
			size = udims[i],
			pos = cellOffset[i],
			sortfunction = sortfunction,
		})
	end

	children.upperHorizontalLine = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, LineWidth),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundColor3 = LineColor,
		BorderSizePixel = 0,
	})

	children.verticalLine1 = Roact.createElement("Frame", {
		Size = UDim2.new(0, LineWidth, 1, 0),
		Position = verticalOffsets[2],
		BackgroundColor3 = LineColor,
		BorderSizePixel = 0,
	})

	children.verticalLine2 = Roact.createElement("Frame", {
		Size = UDim2.new(0, LineWidth, 1, 0),
		Position = verticalOffsets[3],
		BackgroundColor3 = LineColor,
		BorderSizePixel = 0,
	})

	children.lowerHorizontalLine = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, LineWidth),
		Position = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = LineColor,
		BorderSizePixel = 0,
	})

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, HeaderFrameHeight),
		BackgroundTransparency = 1,
	}, children)
end

local function getX(p)
	return p.time
end

local function getActivity(p)
	return p.data[1]
end

local function getRate(p)
	return p.data[2]
end

local function formatScriptsData(p): string
	return string.format("%.3f", p)
end

function ServerScripts:init(p)
	local currentData = p.ServerScriptsData:getCurrentData()

	function self.onSortChanged(sortType)
		local sortType2 = p.ServerScriptsData:getSortType()
		if sortType == sortType2 then
			self:setState({
				reverseSort = not self.state.reverseSort,
			})
		else
			p.ServerScriptsData:setSortType(sortType)
			self:setState({ reverseSort = false })
		end
	end

	function self.getOnButtonPress(expandIndex)
		return function(_, _)
			self:setState({
				expandIndex = self.state.expandIndex ~= expandIndex and expandIndex,
			})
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
		serverScriptsData = currentData,
		expandIndex = nil,
	}
end

function ServerScripts:willUpdate()
	if self.canvasPosConnector then
		self.canvasPosConnector:Disconnect()
	end
end

function ServerScripts:didUpdate()
	if self.scrollingRef.current then
		local canvasPosition = self.scrollingRef.current:GetPropertyChangedSignal("CanvasPosition")
		self.canvasPosConnector = canvasPosition:Connect(self.onCanvasPosChanged)
	end
end

function ServerScripts:didMount()
	self.statsConnector = self.props.ServerScriptsData:Signal():Connect(function(serverScriptsData)
		self:setState({ serverScriptsData = serverScriptsData })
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

function ServerScripts:willUnmount()
	self.statsConnector:Disconnect()
	self.statsConnector = nil
end

function ServerScripts:render()
	local searchTerm = self.props.searchTerm
	local scriptFilters = self.props.scriptFilters
	local layoutOrder = self.props.layoutOrder
	local size = self.props.size

	local serverScriptsData = self.state.serverScriptsData
	local reverseSort = self.state.reverseSort
	local absScrollSize = self.state.absScrollSize
	local canvasPos = self.state.canvasPos

	local elements = ({})
	local len = #serverScriptsData

	if len == 0 then
		return Roact.createElement("TextLabel", {
			Size = size,
			Position = UDim2.new(0, 0, 0, 0),
			Text = "Awaiting Server Scripts Information.",
			TextColor3 = Constants.Color.Text,
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
		})
	end

	local yOffset = 0
	local yOffset2 = -1
	local sum = 0
	local count = 0

	if canvasPos and absScrollSize then
		for i, scriptData in pairs(serverScriptsData) do
			if not searchTerm or string.find(scriptData.name:lower(), searchTerm:lower()) ~= nil then
				count += 1
				local flag = true
				local active = scriptFilters.Active
				local inactive = scriptFilters.Inactive
				local back = scriptData.dataStats.dataSet:back()

				if active ~= inactive then
					if back.data[1] > 0 and inactive or back.data[1] == 0 and active then
						flag = false
					end
				end

				if flag then
					local showGraph = self.state.expandIndex == scriptData.name
					local frameHeight = showGraph and EntryFrameHeight + 2 * LineGraphHeight or EntryFrameHeight

					if yOffset + frameHeight >= canvasPos.Y then
						if sum < absScrollSize.Y then
							local box = back.data[1] > 0 and Constants.Color.ActiveBox or Constants.Color.InactiveBox
							local layoutOrder2 = reverseSort and len - i or i
							local element = Roact.createElement(ServerScriptsEntry, {
								scriptData = scriptData,
								frameHeight = frameHeight,
								showGraph = showGraph,
								layoutOrder = layoutOrder2,
								activityBoxColor = box,
								entryCellSize = entryCellSize,
								cellOffset = cellOffset,
								verticalOffsets = verticalOffsets,
								onButtonPress = self.getOnButtonPress(scriptData.name),

								formatScriptsData = formatScriptsData,
								getX = getX,
								getActivity = getActivity,
								getRate = getRate,
								stringFormatY = formatScriptsData,
							})
							elements[i] = element
						end

						if yOffset2 < 0 then
							yOffset2 = yOffset
						else
							sum += frameHeight
						end
					end
					yOffset += frameHeight
				end
			end
		end
		if count > 0 then
			elements.WindowingPadding = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, yOffset2),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			})
		else
			local text = string.format(NoResultSearchStr, searchTerm)
			elements.emptySearch = Roact.createElement("TextLabel", {
				Size = size,
				Text = text,
				TextColor3 = Constants.Color.Text,
				BackgroundTransparency = 1,
			})
		end
	end

	elements.UIListLayout = Roact.createElement("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	return Roact.createElement("Frame", {
		Size = size,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
	}, {
		Header = constructHeader(self.onSortChanged),

		Entries = Roact.createElement("ScrollingFrame", {
			Position = UDim2.new(0, 0, 0, HeaderFrameHeight),
			Size = UDim2.new(1, 0, 1, -HeaderFrameHeight),
			BackgroundTransparency = 1,
			VerticalScrollBarInset = 1,
			ScrollBarThickness = 5,
			CanvasSize = UDim2.new(1, 0, 0, yOffset),

			[Roact.Ref] = self.scrollingRef,
		}, elements),
	})
end

return DataConsumer(ServerScripts, "ServerScriptsData")