local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local t = require(parent4.t)

local options = {
	minimumItemsPerRow = 2,
	minimumItemWidth = 160,
}

local options2 = {
	minimumItemsPerRow = 1,
	minimumItemWidth = 332,
}

local function getItemMetrics(p, p2, options) -- 1 equivalent call inferred from this helper
	local itemsPerRow = math.floor((p + p2) / (options.minimumItemWidth + p2))
	itemsPerRow = math.max(options.minimumItemsPerRow, itemsPerRow)
	local itemWidth = math.floor((p - (itemsPerRow - 1) * p2) / itemsPerRow)

	return {
		itemsPerRow = itemsPerRow,
		itemWidth = itemWidth,
	}
end

local GridMetrics = {}

local strictInterface = t.strictInterface({
	minimumItemsPerRow = t.intersection(t.integer, t.numberMin(1)),
	minimumItemWidth = t.numberMin(0),
})

local tuple = t.tuple(t.numberMin(0), t.number)

function GridMetrics.makeCustomMetricsGetter(options)
	assert(strictInterface(options))

	return function(a, b)
		assert(tuple(a, b))
		return getItemMetrics(a, b, options) -- inferred equivalent call
	end
end

GridMetrics.getLargeMetrics = GridMetrics.makeCustomMetricsGetter(options2)
GridMetrics.getMediumMetrics = GridMetrics.makeCustomMetricsGetter(options)

function GridMetrics.getSmallMetrics(p, p2)
	local itemsPerRow = GridMetrics.getMediumMetrics(p, p2).itemsPerRow
	local itemsPerRow2 = itemsPerRow + 1
	local itemWidth = math.floor((p - (itemsPerRow2 - 1) * p2) / itemsPerRow2)

	return {
		itemsPerRow = itemsPerRow2,
		itemWidth = itemWidth,
	}
end

function GridMetrics.getMetricsForFixedColumns(p, p2, itemsPerRow)
	local itemWidth = math.floor((p - (itemsPerRow - 1) * p2) / itemsPerRow)

	return {
		itemsPerRow = itemsPerRow,
		itemWidth = itemWidth,
	}
end

return GridMetrics