local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Constants = require(script.Parent.Parent.Parent.Constants)

local SummaryHeaderNames = Constants.NetworkFormatting.SummaryHeaderNames
local SummaryCellWidths = Constants.NetworkFormatting.SummaryCellWidths
local HeaderFrameHeight = Constants.NetworkFormatting.HeaderFrameHeight
local EntryFrameHeight = Constants.NetworkFormatting.EntryFrameHeight

local LineWidth = Constants.GeneralFormatting.LineWidth
local LineColor = Constants.GeneralFormatting.LineColor
local CellPadding = Constants.NetworkFormatting.CellPadding
local Text = Constants.Color.Text

local CellLabel = require(script.Parent.Parent.Parent.Components.CellLabel)
local HeaderButton = require(script.Parent.Parent.Parent.Components.HeaderButton)

local sum = 0
for _, summaryCellWidth in pairs(SummaryCellWidths) do
	sum += summaryCellWidth
end

local v = -sum
local udims = {}
local udims2 = {}
local udims3 = {}

table.insert(udims, UDim2.new(0, CellPadding, 0, 0))
table.insert(udims2, UDim2.new(1, -sum - CellPadding, 0, HeaderFrameHeight))
table.insert(udims3, UDim2.new(1, -sum - CellPadding, 0, EntryFrameHeight))

for _, summaryCellWidth in ipairs(SummaryCellWidths) do
	table.insert(udims, UDim2.new(1, v + CellPadding, 0, 0))
	table.insert(udims2, UDim2.new(0, summaryCellWidth - CellPadding, 0, HeaderFrameHeight))
	table.insert(udims3, UDim2.new(0, summaryCellWidth - CellPadding, 0, EntryFrameHeight))
	v += summaryCellWidth
end

local udims4 = {}
for i, udim in ipairs(udims) do
	udims4[i] = UDim2.new(udim.X.Scale, udim.X.Offset - CellPadding, udim.Y.Scale, udim.Y.Offset)
end

local NetworkSummary = Roact.Component:extend("NetworkSummary")

function NetworkSummary:render()
	local width = self.props.width
	local httpSummaryTable = self.props.httpSummaryTable or {}
	local layoutOrder = self.props.layoutOrder

	local children = ({})
	children.UIListLayout = Roact.createElement("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	local children2 = ({})
	children2.UpperHorizontalLine = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, LineWidth),
		BackgroundColor3 = LineColor,
		BorderSizePixel = 0,
	})
	children2.LowerHorizontalLine = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, LineWidth),
		Position = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = LineColor,
		BorderSizePixel = 0,
	})

	for i = 2, #udims4 do
		local text = string.format("VerticalLine_%d", i)
		children2[text] = Roact.createElement("Frame", {
			Size = UDim2.new(0, LineWidth, 0, HeaderFrameHeight),
			Position = udims4[i],
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		})
	end

	for i, text in ipairs(SummaryHeaderNames) do
		children2[text] = Roact.createElement(HeaderButton, {
			text = text,
			size = udims2[i],
			pos = udims[i],
		})
	end
	children.Header = Roact.createElement("Frame", {
		Size = UDim2.new(0, width, 0, HeaderFrameHeight),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
	}, children2)

	local count = 0
	for _, httpSummary in pairs(httpSummaryTable) do
		count += 1

		local children3 = {}

		children3.RequestType = Roact.createElement(CellLabel, {
			text = httpSummary.RequestType,
			size = udims2[1],
			pos = udims[1],
		})

		children3.RequestCount = Roact.createElement(CellLabel, {
			text = httpSummary.RequestCount,
			size = udims2[2],
			pos = udims[2],
		})

		children3.FailedCount = Roact.createElement(CellLabel, {
			text = httpSummary.FailedCount,
			size = udims2[3],
			pos = udims[3],
		})

		children3.AverageTime = Roact.createElement(CellLabel, {
			text = string.format("%.3f", httpSummary.AverageTime),
			size = udims2[4],
			pos = udims[4],
		})

		children3.MinTime = Roact.createElement(CellLabel, {
			text = string.format("%.3f", httpSummary.MinTime),
			size = udims2[5],
			pos = udims[5],
		})

		children3.MaxTime = Roact.createElement(CellLabel, {
			text = string.format("%.3f", httpSummary.MaxTime),
			size = udims2[6],
			pos = udims[6],
		})

		children3.LowerHorizontalLine = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, LineWidth),
			Position = UDim2.new(0, 0, 1, 0),
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		})

		for i = 2, #udims4 do
			local text = string.format("VerticalLine_%d", i)
			children3[text] = Roact.createElement("Frame", {
				Size = UDim2.new(0, LineWidth, 1, 0),
				Position = udims4[i],
				BackgroundColor3 = LineColor,
				BorderSizePixel = 0,
			})
		end

		children[httpSummary.RequestType] = Roact.createElement("Frame", {
			Size = UDim2.new(0, width, 0, EntryFrameHeight),
			BackgroundTransparency = 1,
			LayoutOrder = count + 1,
		}, children3)
	end

	if count == 0 then
		children.Padding = Roact.createElement("TextLabel", {
			Size = UDim2.new(0, width, 0, EntryFrameHeight),
			Text = "No Summary Data Found",
			TextColor3 = Text,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
		})
		count = 1
	end

	local yOffset = count * EntryFrameHeight + HeaderFrameHeight

	return Roact.createElement("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, yOffset),
		ScrollingEnabled = false,
		ScrollBarThickness = 0,
		BackgroundTransparency = 1,

		LayoutOrder = layoutOrder,
	}, children)
end

return NetworkSummary