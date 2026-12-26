local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local LayoutRuntime = require(ViewRecycler.Core.Layout.LayoutRuntime)
local Types = require(ViewRecycler.Core.Types)
local staticParts = require(ViewRecycler.Core.Layout.staticParts)

local function grid(data)
	assert(data.itemLength > 0, "Layout.grid: itemLength must be positive")
	assert(
		(data.crossAxisCount ~= nil) ~= (data.crossAxisItemLength ~= nil),
		"Layout.grid: provide exactly one of crossAxisCount or crossAxisItemLength"
	)

	local itemLength = data.itemLength
	local spacing = data.spacing or 0
	local paddingBefore = data.paddingBefore or 0
	local paddingAfter = data.paddingAfter or 0
	local sum = itemLength + spacing

	local crossAxisCount = data.crossAxisCount or 1
	local lastIndex = 0

	local function rowCount(): number -- 3 equivalent calls inferred from this helper
		return math.ceil(lastIndex / crossAxisCount)
	end

	local function getItemCount()
		return lastIndex
	end

	local function getContentLength()
		local rowCount2 = rowCount() -- inferred equivalent call
		if rowCount2 == 0 then
			return 0
		end
		return paddingBefore + rowCount2 * itemLength + (rowCount2 - 1) * spacing + paddingAfter
	end

	local function getItemLayout(x: number)
		local v = (x - 1) // crossAxisCount + 1
		return {
			startOffset = paddingBefore + (v - 1) * sum,
			length = itemLength,
			crossAxisIndex = (x - 1) % crossAxisCount + 1,
			crossAxisCount = crossAxisCount,
		}
	end

	local function getIntersectingIndexRange(a: number, b: number)
		if lastIndex == 0 or a >= b then
			return Types.EMPTY_INDEX_RANGE
		end

		local v = 1
		local difference = a - paddingBefore
		if difference > 0 then
			v = difference // sum + 1
			local sum2 = paddingBefore + (v - 1) * sum + itemLength
			if sum2 <= a then
				v += 1
			end
		end

		local difference2 = b - paddingBefore
		if difference2 <= 0 then
			return Types.EMPTY_INDEX_RANGE
		end
		local v2 = difference2 // sum + 1
		if b <= paddingBefore + (v2 - 1) * sum then
			v2 -= 1
		end

		v = math.max(1, v)
		v2 = math.min(rowCount(), v2) -- inferred equivalent call
		if v > v2 then
			return Types.EMPTY_INDEX_RANGE
		end

		return {
			firstIndex = (v - 1) * crossAxisCount + 1,
			lastIndex = math.min(lastIndex, v2 * crossAxisCount),
		}
	end

	local function expandIndexRange(p, p2: number, p3: number?)
		local v = (p.firstIndex - 1) // crossAxisCount + 1
		local v2 = (p.lastIndex - 1) // crossAxisCount + 1
		v = math.max(1, v - p2)
		v2 = math.min(rowCount(), v2 + (p3 or p2)) -- inferred equivalent call
		return {
			firstIndex = (v - 1) * crossAxisCount + 1,
			lastIndex = math.min(lastIndex, v2 * crossAxisCount),
		}
	end

	local function applyDataSourceChange(p): boolean
		local previousIndex = lastIndex
		if p.type == DataSourceChangeType.Reset then
			lastIndex = #p.keys
		elseif p.type == DataSourceChangeType.Insert then
			lastIndex += #p.keys
		elseif p.type == DataSourceChangeType.Remove then
			lastIndex -= #p.keys
		end
		return lastIndex ~= previousIndex
	end

	local function setViewportCrossAxisLength(viewportCrossAxisLength: number): boolean
		if data.crossAxisItemLength == nil then
			return false
		end
		local clamped = math.max(1, viewportCrossAxisLength // data.crossAxisItemLength)
		if clamped ~= crossAxisCount then
			crossAxisCount = clamped
			return true
		end
		return false
	end

	return {
		getItemCount = getItemCount,
		getContentLength = getContentLength,
		getIntersectingIndexRange = getIntersectingIndexRange,
		expandIndexRange = expandIndexRange,
		getItemLayout = getItemLayout,
		updateItemMeasurement = staticParts.updateItemMeasurementNoop,
		requiresItemMeasurement = staticParts.requiresItemMeasurementFalse,
		applyDataSourceChange = applyDataSourceChange,
		setViewportCrossAxisLength = setViewportCrossAxisLength,
		destroy = staticParts.noop,
	}
end

return grid