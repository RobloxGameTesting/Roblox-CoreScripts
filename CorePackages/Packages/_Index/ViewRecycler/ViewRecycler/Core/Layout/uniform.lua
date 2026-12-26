local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local LayoutRuntime = require(ViewRecycler.Core.Layout.LayoutRuntime)
local Types = require(ViewRecycler.Core.Types)
local staticParts = require(ViewRecycler.Core.Layout.staticParts)

local function uniform(options)
	assert(options.itemLength > 0, "Layout.uniform: itemLength must be positive")

	local itemLength = options.itemLength
	local spacing = options.spacing or 0
	local paddingBefore = options.paddingBefore or 0
	local paddingAfter = options.paddingAfter or 0
	local sum = itemLength + spacing

	local itemCount = 0

	local function getItemCount()
		return itemCount
	end

	local function getContentLength()
		if itemCount == 0 then
			return 0
		end
		return paddingBefore + itemCount * itemLength + (itemCount - 1) * spacing + paddingAfter
	end

	local function getItemLayout(x: number)
		return {
			startOffset = paddingBefore + (x - 1) * sum,
			length = itemLength,
		}
	end

	local function getItemLayouts(start: number, limit: number, list)
		for i = start, limit do
			list[i - start + 1] = {
				startOffset = paddingBefore + (i - 1) * sum,
				length = itemLength,
			}
		end
	end

	local function getIntersectingIndexRange(a: number, b: number)
		if itemCount == 0 or a >= b then
			return Types.EMPTY_INDEX_RANGE
		end

		local firstIndex = 1
		local difference = a - paddingBefore
		if difference > 0 then
			firstIndex = difference // sum + 1
			local sum2 = paddingBefore + (firstIndex - 1) * sum + itemLength
			if sum2 <= a then
				firstIndex += 1
			end
		end

		local difference2 = b - paddingBefore
		if difference2 <= 0 then
			return Types.EMPTY_INDEX_RANGE
		end
		local lastIndex = difference2 // sum + 1
		if b <= paddingBefore + (lastIndex - 1) * sum then
			lastIndex -= 1
		end

		firstIndex = math.max(1, firstIndex)
		lastIndex = math.min(itemCount, lastIndex)
		if firstIndex > lastIndex then
			return Types.EMPTY_INDEX_RANGE
		end
		return { firstIndex = firstIndex, lastIndex = lastIndex }
	end

	local function applyDataSourceChange(p): boolean
		local previousSum = itemCount
		if p.type == DataSourceChangeType.Reset then
			itemCount = #p.keys
		elseif p.type == DataSourceChangeType.Insert then
			itemCount += #p.keys
		elseif p.type == DataSourceChangeType.Remove then
			itemCount -= #p.keys
		end

		return itemCount ~= previousSum
	end

	return {
		getItemCount = getItemCount,
		getContentLength = getContentLength,
		getIntersectingIndexRange = getIntersectingIndexRange,
		expandIndexRange = function(p, p2, p3)
			return staticParts.expandItemRange(p, p2, p3 or p2, itemCount)
		end,
		getItemLayout = getItemLayout,
		getItemLayouts = getItemLayouts,
		updateItemMeasurement = staticParts.updateItemMeasurementNoop,
		requiresItemMeasurement = staticParts.requiresItemMeasurementFalse,
		applyDataSourceChange = applyDataSourceChange,
		setViewportCrossAxisLength = staticParts.geometryUnchanged,
		destroy = staticParts.noop,
	}
end

return uniform