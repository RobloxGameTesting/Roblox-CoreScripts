local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Breakpoint = require(Foundation.Enums.Breakpoint)
local Dash = require(parent.Dash)
local ResponsiveContext = require(Foundation.Providers.Responsive.ResponsiveContext)
local Types = require(Foundation.Components.Types)

local function getColumnMetrics(p, key, value)
	local column = p.grid.columns[key]
	local colCount = column

	if value then
		if type(value) == "table" then
			value = value[p.breakpoint.shortNames[key]] or column
		end

		colCount = math.clamp(value, 0, column)
	end

	return {
		colCount = colCount,
		gutterCount = math.max(0, colCount - 1),
	}
end

local function getGridMetrics(p, key, p2: number, value)
	local columnMetrics = getColumnMetrics(p, key)
	local columnMetrics2 = if value then getColumnMetrics(p, key, value) else columnMetrics
	local grid = p.grid
	local gapHeight = grid.gaps[key]
	local gutterWidth = grid.gutters[key]
	local margin = grid.margins[key]

	local gridWidth = math.max(0, p2 - margin * 2)

	local product = columnMetrics.gutterCount * gutterWidth
	local product2 = columnMetrics2.gutterCount * gutterWidth
	local colWidth = math.max(0, (gridWidth - product) / columnMetrics.colCount)

	local cellWidth
	if gridWidth > product then
		cellWidth = math.floor(colWidth * columnMetrics2.colCount + product2)
	else
		cellWidth = 0
	end

	local udim = UDim2.fromOffset(cellWidth, 0)

	return Dash.assign({
		full = Dash.assign(columnMetrics, { margin = margin }),
		margin = margin,
		colWidth = colWidth,
		gapHeight = gapHeight,
		gutterWidth = gutterWidth,
		gridWidth = gridWidth,
		cellSize = udim,
		cellWidth = cellWidth,
	}, columnMetrics2)
end

return getGridMetrics