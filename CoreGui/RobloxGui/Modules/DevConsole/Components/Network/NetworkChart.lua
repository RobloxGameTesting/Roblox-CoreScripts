local CorePackages = game:GetService("CorePackages")
local TextService = game:GetService("TextService")
local Roact = require(CorePackages.Packages.Roact)

local Constants = require(script.Parent.Parent.Parent.Constants)

local ChartHeaderNames = Constants.NetworkFormatting.ChartHeaderNames
local ChartCellWidths = Constants.NetworkFormatting.ChartCellWidths
local CellPadding = Constants.NetworkFormatting.CellPadding
local HeaderFrameHeight = Constants.NetworkFormatting.HeaderFrameHeight
local EntryFrameHeight = Constants.NetworkFormatting.EntryFrameHeight
local LineWidth = Constants.GeneralFormatting.LineWidth
local LineColor = Constants.GeneralFormatting.LineColor

local MainWindow = Constants.DefaultFontSize.MainWindow
local mainWindow = Constants.Font.MainWindow
local ResponseStrHeight = Constants.NetworkFormatting.ResponseStrHeight
local ResponseWidthRatio = Constants.NetworkFormatting.ResponseWidthRatio

local Components = script.Parent.Parent.Parent.Components
local HeaderButton = require(Components.HeaderButton)
local NetworkChartEntry = require(script.Parent.NetworkChartEntry)

local sum = 0
for _, chartCellWidth in pairs(ChartCellWidths) do
	sum += chartCellWidth
end

local sum2 = 0
local cellOffset = {}
local udims = {}
local entryCellSize = {}

for _, chartCellWidth in ipairs(ChartCellWidths) do
	table.insert(cellOffset, UDim2.new(0, sum2 + CellPadding, 0, 0))
	table.insert(udims, UDim2.new(0, chartCellWidth - CellPadding, 0, HeaderFrameHeight))
	table.insert(entryCellSize, UDim2.new(0, chartCellWidth - CellPadding, 0, EntryFrameHeight))
	sum2 += chartCellWidth
end

table.insert(cellOffset, UDim2.new(0, sum2 + CellPadding, 0, 0))
table.insert(udims, UDim2.new(1, -sum - CellPadding, 0, HeaderFrameHeight))
table.insert(entryCellSize, UDim2.new(1, -sum - CellPadding, 0, EntryFrameHeight))

local verticalOffsets = {}
for i, vector in ipairs(cellOffset) do
	verticalOffsets[i] = UDim2.new(vector.X.Scale, vector.X.Offset - CellPadding, vector.Y.Scale, vector.Y.Offset)
end

local NetworkChart = Roact.Component:extend("NetworkChart")

function NetworkChart:init()
	function self.getOnExpandEntry(expandIndex)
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

	self.ref = Roact.createRef()
	self.scrollingRef = Roact.createRef()

	self.state = { expandIndex = false }
end

function NetworkChart:willUpdate()
	if self.canvasPosConnector then
		self.canvasPosConnector:Disconnect()
	end
end

function NetworkChart:didUpdate()
	if self.scrollingRef.current then
		local canvasPosition = self.scrollingRef.current:GetPropertyChangedSignal("CanvasPosition")
		self.canvasPosConnector = canvasPosition:Connect(self.onCanvasPosChanged)

		local absoluteSize = self.scrollingRef.current.AbsoluteSize
		if self.state.absScrollSize ~= absoluteSize then
			self:setState({ absScrollSize = absoluteSize })
		end
	end
end

function NetworkChart:didMount()
	if self.scrollingRef.current then
		local canvasPosition = self.scrollingRef.current:GetPropertyChangedSignal("CanvasPosition")
		self.canvasPosConnector = canvasPosition:Connect(self.onCanvasPosChanged)

		self:setState({
			absScrollSize = self.scrollingRef.current.AbsoluteSize,
			canvasPos = self.scrollingRef.current.CanvasPosition,
		})
	end
end

function NetworkChart:render()
	local httpEntryList = self.props.httpEntryList or {}
	local chartHeight = self.props.chartHeight
	local width = self.props.width
	local searchTerm = self.props.searchTerm
	local layoutOrder = self.props.layoutOrder
	local reverseSort = self.props.reverseSort

	local onSortChanged = self.props.onSortChanged

	local expandIndex = self.state.expandIndex
	local absScrollSize = self.state.absScrollSize
	local canvasPos = self.state.canvasPos

	local children = {}
	for i, text in ipairs(ChartHeaderNames) do
		children[text] = Roact.createElement(HeaderButton, {
			text = text,
			size = udims[i],
			pos = cellOffset[i],

			sortfunction = onSortChanged,
		})
	end

	for i = 2, #verticalOffsets do
		local text = string.format("VerticalLine_%d", i)
		children[text] = Roact.createElement("Frame", {
			Size = UDim2.new(0, LineWidth, 0, HeaderFrameHeight),
			Position = verticalOffsets[i],
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		})
	end

	local children2 = ({})
	local yOffset = 0
	local yOffset2 = -1
	local sum = 0

	local len = #httpEntryList
	local count = 0
	children2.UIListLayout = Roact.createElement("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	if canvasPos and absScrollSize then
		for i, entry in ipairs(httpEntryList) do
			local hasStart = true
			if searchTerm ~= "" then
				hasStart = string.find(entry.RequestType:lower(), searchTerm:lower()) ~= nil
					or string.find(entry.Url:lower(), searchTerm:lower()) ~= nil
			end

			if entry.RequestType ~= "Default" and hasStart then
				count += 1

				local showResponse = expandIndex == entry.Num
				local yOffset3 = EntryFrameHeight
				local responseBodyHeight = 0

				if showResponse then
					yOffset3 += ResponseStrHeight
					if self.ref.current then
						local vector2 = Vector2.new(self.ref.current.AbsoluteSize.X * ResponseWidthRatio, 100_000_000)
						local textSize = TextService:GetTextSize(entry.Response, MainWindow, mainWindow, vector2)

						responseBodyHeight = ResponseStrHeight + textSize.Y
						yOffset3 += responseBodyHeight
					end
				end

				if yOffset + yOffset3 >= canvasPos.Y then
					if sum < absScrollSize.Y then
						local v = reverseSort and len - i or i

						children2[i] = Roact.createElement(NetworkChartEntry, {
							size = UDim2.new(1, 0, 0, yOffset3),
							entry = entry,
							entryCellSize = entryCellSize,
							cellOffset = cellOffset,
							verticalOffsets = verticalOffsets,
							showResponse = showResponse,
							responseBodyHeight = responseBodyHeight,
							layoutOrder = v + 1,

							onButtonPress = self.getOnExpandEntry(entry.Num),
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
		if count > 0 then
			children2.WindowingPadding = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, yOffset2),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			})
		end
	end

	if len == 0 or count == 0 then
		children2["NONE FOUND"] = Roact.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 0, chartHeight),
			Text = "No Network Entries Found",
			TextColor3 = Constants.Color.Text,
			BackgroundTransparency = 1,
		})
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, chartHeight),
		BackgroundTransparency = 1,
		ClipsDescendants = true,

		LayoutOrder = layoutOrder,
		[Roact.Ref] = self.ref,
	}, {
		Layout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		Header = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, HeaderFrameHeight),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
		}, children),

		HorizontalLine_1 = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, LineWidth),
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
			BackgroundTransparency = 0,
			LayoutOrder = 2,
		}),

		scrollingFrameEntries = Roact.createElement("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, -HeaderFrameHeight),
			CanvasSize = UDim2.new(0, width, 0, yOffset),
			ScrollBarThickness = 6,
			BackgroundTransparency = 1,
			LayoutOrder = 3,

			[Roact.Ref] = self.scrollingRef,
		}, children2),
	})
end

return NetworkChart