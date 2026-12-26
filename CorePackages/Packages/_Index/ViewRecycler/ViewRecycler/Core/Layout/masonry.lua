local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local LayoutRuntime = require(ViewRecycler.Core.Layout.LayoutRuntime)
local Types = require(ViewRecycler.Core.Types)
local staticParts = require(ViewRecycler.Core.Layout.staticParts)

local function validateNonNegative(value: string, p: number) -- 4 equivalent calls inferred from this helper
	if p < 0 or p >= math.huge then
		assert(false, `Layout.masonry: {value} must be finite and non-negative`)
	end
end

local function masonry(data)
	assert(type(data.getItemLength) == "function", "Layout.masonry: getItemLength must be a function")
	assert(
		(data.crossAxisCount ~= nil) ~= (data.crossAxisItemLength ~= nil),
		"Layout.masonry: provide exactly one of crossAxisCount or crossAxisItemLength"
	)

	if data.crossAxisCount ~= nil then
		assert(
			data.crossAxisCount > 0 and data.crossAxisCount % 1 == 0,
			"Layout.masonry: crossAxisCount must be a positive integer"
		)
	end

	if data.crossAxisItemLength ~= nil then
		assert(
			data.crossAxisItemLength > 0 and data.crossAxisItemLength < math.huge,
			"Layout.masonry: crossAxisItemLength must be finite and positive"
		)
	end

	local getItemLength = data.getItemLength
	local spacing = data.spacing or 0
	local crossAxisSpacing = data.crossAxisSpacing or 0
	local paddingBefore = data.paddingBefore or 0
	local paddingAfter = data.paddingAfter or 0
	validateNonNegative("spacing", spacing) -- inferred equivalent call
	validateNonNegative("crossAxisSpacing", crossAxisSpacing) -- inferred equivalent call
	validateNonNegative("paddingBefore", paddingBefore) -- inferred equivalent call
	validateNonNegative("paddingAfter", paddingAfter) -- inferred equivalent call

	local crossAxisCount = data.crossAxisCount or 1
	local clone = {}
	local itemLayouts = {}
	local list = {}
	local contentLength = 0
	local flag = true

	local function markGeometryDirty() -- 2 equivalent calls inferred from this helper
		flag = true
	end

	local function rebuildGeometry()
		if not flag then
			return
		end
		table.clear(itemLayouts)
		table.clear(list)

		local list2 = table.create(crossAxisCount, paddingBefore)
		for i = 1, crossAxisCount do
			list2[i] = paddingBefore
			list[i] = {}
		end

		for i = 1, #clone do
			local itemLength = getItemLength(i)
			if type(itemLength) ~= "number" or itemLength <= 0 or itemLength >= math.huge then
				assert(false, `Layout.masonry: getItemLength({i}) must return a finite positive number`)
			end

			local crossAxisIndex = 1
			local startOffset = list2[1]
			for j = 2, crossAxisCount do
				local item = list2[j]
				if item < startOffset then
					crossAxisIndex = j
					startOffset = item
				end
			end

			itemLayouts[i] = {
				startOffset = startOffset,
				length = itemLength,
				crossAxisIndex = crossAxisIndex,
				crossAxisCount = crossAxisCount,
				crossAxisSpacing = crossAxisSpacing,
			}
			table.insert(list[crossAxisIndex], i)
			list2[crossAxisIndex] = startOffset + itemLength + spacing
		end

		if #clone == 0 then
			contentLength = 0
			flag = false
			return
		end
		local currentPaddingBefore = paddingBefore
		for i = 1, crossAxisCount do
			currentPaddingBefore = math.max(currentPaddingBefore, list2[i])
		end
		contentLength = currentPaddingBefore - spacing + paddingAfter
		flag = false
	end

	local function getItemCount()
		return #clone
	end

	local function getContentLength()
		rebuildGeometry()
		return contentLength
	end

	local function getItemLayout(key: number)
		rebuildGeometry()
		local itemLayout = itemLayouts[key]
		if itemLayout == nil then
			assert(false, `Layout.masonry: item index {key} is out of bounds`)
		end
		return itemLayout
	end

	local function firstIntersectingInColumn(list, p: number, p2: number)
		if #list == 0 then
			return nil, nil
		end

		local v = 1
		local v2 = #list
		while v < v2 do
			local v3 = (v + v2) // 2
			local itemLayout = itemLayouts[list[v3]]
			if p < itemLayout.startOffset + itemLayout.length then
				v2 = v3
			else
				v = v3 + 1
			end
		end

		local itemLayout = itemLayouts[list[v]]

		if p >= itemLayout.startOffset + itemLayout.length or p2 <= itemLayout.startOffset then
			return nil, nil
		end

		local v3 = v
		local v4 = #list
		while v3 < v4 do
			local v5 = (v3 + v4 + 1) // 2
			if itemLayouts[list[v5]].startOffset < p2 then
				v3 = v5
			else
				v4 = v5 - 1
			end
		end
		return list[v], list[v3]
	end

	local function getIntersectingIndexRange(a: number, b: number)
		rebuildGeometry()
		if #clone == 0 or a >= b then
			return Types.EMPTY_INDEX_RANGE
		end

		local firstIndex
		local lastIndex

		for i = 1, crossAxisCount do
			local v, v2 = firstIntersectingInColumn(list[i], a, b)
			if v ~= nil then
				firstIndex = if firstIndex == nil then v else math.min(firstIndex, v)
				lastIndex = if lastIndex == nil then v2 else math.max(lastIndex, v2)
			end
		end
		if firstIndex == nil then
			return Types.EMPTY_INDEX_RANGE
		end
		return {
			firstIndex = firstIndex,
			lastIndex = lastIndex,
		}
	end

	local function applyDataSourceChange(data): boolean
		if data.type == DataSourceChangeType.Reset then
			clone = table.clone(data.keys)
		elseif data.type == DataSourceChangeType.Insert then
			for i, key in data.keys do
				table.insert(clone, data.index + i - 1, key)
			end
		elseif data.type == DataSourceChangeType.Remove then
			for _, key in data.keys do
				assert(clone[data.index] == key, "Layout.masonry: remove keys do not match current order")

				table.remove(clone, data.index)
			end
		elseif data.type == DataSourceChangeType.Move then
			assert(clone[data.fromIndex] == data.key, "Layout.masonry: move key does not match current order")

			table.remove(clone, data.fromIndex)
			table.insert(clone, data.toIndex, data.key)
		elseif data.type == DataSourceChangeType.Reorder then
			clone = table.clone(data.keys)
		end
		markGeometryDirty() -- inferred equivalent call
		return true
	end

	local function setViewportCrossAxisLength(viewportCrossAxisLength: number): boolean
		if data.crossAxisItemLength == nil then
			return false
		end
		local crossAxisItemLength = data.crossAxisItemLength
		local clamped = math.max(
			1,
			(viewportCrossAxisLength + crossAxisSpacing) // (crossAxisItemLength + crossAxisSpacing)
		)
		if clamped ~= crossAxisCount then
			crossAxisCount = clamped
			markGeometryDirty() -- inferred equivalent call
			return true
		end
		return false
	end

	return {
		getItemCount = getItemCount,
		getContentLength = getContentLength,
		getIntersectingIndexRange = getIntersectingIndexRange,
		expandIndexRange = function(p, p2, p3)
			return staticParts.expandItemRange(p, p2, p3 or p2, #clone)
		end,
		getItemLayout = getItemLayout,
		updateItemMeasurement = staticParts.updateItemMeasurementNoop,
		requiresItemMeasurement = staticParts.requiresItemMeasurementFalse,
		applyDataSourceChange = applyDataSourceChange,
		setViewportCrossAxisLength = setViewportCrossAxisLength,
		destroy = staticParts.noop,
	}
end

return masonry