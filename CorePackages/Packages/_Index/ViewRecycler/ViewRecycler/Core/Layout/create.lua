local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local LayoutRuntime = require(ViewRecycler.Core.Layout.LayoutRuntime)
local Types = require(ViewRecycler.Core.Types)
local staticParts = require(ViewRecycler.Core.Layout.staticParts)

local function create(p)
	local getItemLayout = p.getItemLayout
	local itemCount = 0

	local function getItemCount()
		return itemCount
	end

	local function getContentLength()
		if itemCount == 0 then
			return 0
		end
		local itemLayout = getItemLayout(itemCount)
		return itemLayout.startOffset + itemLayout.length
	end

	local function getIntersectingIndexRange(p: number, p2: number)
		if itemCount == 0 or p >= p2 then
			return Types.EMPTY_INDEX_RANGE
		end

		local firstIndex, currentItemCount = 1, itemCount
		while firstIndex < currentItemCount do
			local v = (firstIndex + currentItemCount) // 2
			local itemLayout = getItemLayout(v)
			if p < itemLayout.startOffset + itemLayout.length then
				currentItemCount = v
			else
				firstIndex = v + 1
			end
		end

		local itemLayout = getItemLayout(firstIndex)
		if p >= itemLayout.startOffset + itemLayout.length then
			return Types.EMPTY_INDEX_RANGE
		end

		local lastIndex, currentItemCount2 = 1, itemCount
		while lastIndex < currentItemCount2 do
			local v = (lastIndex + currentItemCount2 + 1) // 2
			if getItemLayout(v).startOffset < p2 then
				lastIndex = v
			else
				currentItemCount2 = v - 1
			end
		end

		if p2 <= getItemLayout(lastIndex).startOffset or firstIndex > lastIndex then
			return Types.EMPTY_INDEX_RANGE
		end

		return { firstIndex = firstIndex, lastIndex = lastIndex }
	end

	local function applyDataSourceChange(p): boolean
		if p.type == DataSourceChangeType.Reset then
			itemCount = #p.keys
		elseif p.type == DataSourceChangeType.Insert then
			itemCount += #p.keys
		elseif p.type == DataSourceChangeType.Remove then
			itemCount -= #p.keys
		end

		return true
	end

	return {
		getItemCount = getItemCount,
		getContentLength = getContentLength,
		getIntersectingIndexRange = getIntersectingIndexRange,
		expandIndexRange = function(p, p2, p3)
			return staticParts.expandItemRange(p, p2, p3 or p2, itemCount)
		end,
		getItemLayout = getItemLayout,
		updateItemMeasurement = staticParts.updateItemMeasurementNoop,
		requiresItemMeasurement = staticParts.requiresItemMeasurementFalse,
		applyDataSourceChange = applyDataSourceChange,
		setViewportCrossAxisLength = staticParts.geometryUnchanged,
		destroy = staticParts.noop,
	}
end

return create