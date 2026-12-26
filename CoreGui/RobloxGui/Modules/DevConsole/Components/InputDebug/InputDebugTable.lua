local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local Roact = require(CorePackages.Packages.Roact)

local Package = script.Parent.Parent
local CellLabel = require(Package.CellLabel)
local HeaderButton = require(Package.HeaderButton)

local Constants = require(script.Parent.Parent.Parent.Constants)
local InputDebugConstants = require(script.Parent.InputDebugConstants)
local LineWidth = Constants.GeneralFormatting.LineWidth
local LineColor = InputDebugConstants.LineColor
local CellPadding = InputDebugConstants.CellPadding
local HeaderFrameHeight = InputDebugConstants.HeaderFrameHeight
local EntryFrameHeight = InputDebugConstants.EntryFrameHeight

local function columnOffsets(cellWidths) -- 1 equivalent call inferred from this helper
	local sums = {}
	local sum = 0
	for _, cellWidth in ipairs(cellWidths) do
		table.insert(sums, sum)
		sum += cellWidth
	end
	return sums
end

local function verticalLines(list, yOffset: number?)
	local children = {}
	local udim = if yOffset ~= nil then UDim2.fromOffset(LineWidth, yOffset) else UDim2.new(0, LineWidth, 1, 0)
	for i = 2, #list do
		children[string.format("VerticalLine_%d", i)] = Roact.createElement("Frame", {
			Size = udim,
			Position = UDim2.fromScale(list[i], 0),
			BackgroundColor3 = LineColor,
			BorderSizePixel = 0,
		})
	end
	return children
end

local function horizontalLine(yScale: number, yOffset: number)
	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, LineWidth),
		Position = UDim2.new(0, 0, yScale, yOffset),
		BackgroundColor3 = LineColor,
		BorderSizePixel = 0,
	})
end

local function InputDebugTable(props)
	local headers = props.headers
	local cellWidths = props.cellWidths
	local rows = props.rows
	local sums = columnOffsets(cellWidths) -- inferred equivalent call
	local children = {
		Layout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}

	local children2 = verticalLines(sums, HeaderFrameHeight)
	for i, text in ipairs(headers) do
		children2[text] = Roact.createElement(HeaderButton, {
			text = text,
			size = UDim2.new(cellWidths[i], -CellPadding, 0, HeaderFrameHeight),
			pos = UDim2.new(sums[i], CellPadding, 0, 0),
		})
	end
	children2.upperHorizontalLine = horizontalLine(0, 0)
	children2.lowerHorizontalLine = horizontalLine(1, -LineWidth)
	children.Header = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, HeaderFrameHeight),
		BackgroundColor3 = InputDebugConstants.TableHeaderColor,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		LayoutOrder = 1,
	}, children2)

	if #rows == 0 then
		children.Empty = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, EntryFrameHeight),
			BackgroundColor3 = InputDebugConstants.RowColor,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			LayoutOrder = 2,
		}, {
			Label = Roact.createElement(CellLabel, {
				text = props.emptyText or "None",
				size = UDim2.new(1, -CellPadding, 1, 0),
				pos = UDim2.fromOffset(CellPadding, 0),
			}),
		})
	else
		for i, list in ipairs(rows) do
			local children3 = verticalLines(sums)
			for j, text in ipairs(list) do
				children3[string.format("Cell_%d", j)] = Roact.createElement(CellLabel, {
					text = text,
					size = UDim2.new(cellWidths[j], -CellPadding, 0, EntryFrameHeight),
					pos = UDim2.new(sums[j], CellPadding, 0, 0),
					automaticSize = Enum.AutomaticSize.Y,
				})
			end
			children3.lowerHorizontalLine = horizontalLine(1, -LineWidth)
			children[string.format("Row_%d", i)] = Roact.createElement("Frame", {
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = if i % 2 == 0 then InputDebugConstants.AltRowColor else InputDebugConstants.RowColor,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				LayoutOrder = i + 1,
			}, children3)
		end
	end

	return Roact.createElement("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
	}, children)
end

return InputDebugTable