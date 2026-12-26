local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact084
local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local AveragePropagation = require(ViewRecycler.Core.Layout.Policies.AveragePropagation)
local CollapsedEstimatedTree = require(ViewRecycler.Core.Layout.SizeTree.CollapsedEstimatedTree)
local DataSourceChangeType = require(ViewRecycler.Core.Enums.DataSourceChangeType)
local DetachedMeasurementCache = require(ViewRecycler.Core.Layout.Policies.DetachedMeasurementCache)
local LayoutRuntime = require(ViewRecycler.Core.Layout.LayoutRuntime)
local Types = require(ViewRecycler.Core.Types)
local createDebugLogger = require(ViewRecycler.Internal.createDebugLogger)
local staticParts = require(ViewRecycler.Core.Layout.staticParts)

local debugLogger = createDebugLogger("Layout.measured")

local function measured(options)
	local options2 = options or {}
	local estimatedItemLength = options2.estimatedItemLength or 50
	local estimationPolicy = options2.estimationPolicy
		or AveragePropagation.new({ initialAverage = estimatedItemLength })
	local detachedMeasurementCache = DetachedMeasurementCache.new(options2.detachedMeasurementCapacity)

	local getEstimatedItemLength
	if FFlagViewRecyclerReact084 then
		getEstimatedItemLength = options2.getEstimatedItemLength
	end

	local collapsedEstimatedTree = CollapsedEstimatedTree.new(estimatedItemLength)
	local dict = {}
	local set = {}
	local list = {}
	local sum = 0
	local count = 0
	local currentFirstIndex
	local startOffset = 0
	local length = 0

	local estimates, list2, list3, queueEstimate
	if FFlagViewRecyclerReact084 then
		estimates = {}
		list2 = {}
		list3 = {}

		function queueEstimate(p: string, p2: number)
			if getEstimatedItemLength ~= nil then
				table.insert(list2, p)
				table.insert(list3, p2)
			end
		end
	end

	local function average() -- 3 equivalent calls inferred from this helper
		return if count > 0 then sum / count else estimatedItemLength
	end

	local function addActiveMeasurement(key: string, p: number) -- 2 equivalent calls inferred from this helper
		dict[key] = p
		sum += p
		count += 1
	end

	local function restoreActiveMeasurement(p: string) -- 3 equivalent calls inferred from this helper
		local result = detachedMeasurementCache.take(p)
		if result ~= nil then
			addActiveMeasurement(p, result) -- inferred equivalent call
		end
	end

	local function detachActiveMeasurement(key: string) -- 2 equivalent calls inferred from this helper
		local entry = dict[key]
		if entry == nil then
			return
		end
		dict[key] = nil
		sum -= entry
		count -= 1
		detachedMeasurementCache.put(key, entry)
	end

	local function getItemCount()
		return collapsedEstimatedTree.length()
	end

	local function getContentLength()
		return collapsedEstimatedTree.totalSum()
	end

	local function getItemLayout(p: number)
		if currentFirstIndex == p then
			return {
				startOffset = startOffset,
				length = length,
			}
		end
		return {
			startOffset = collapsedEstimatedTree.prefixSum(p),
			length = collapsedEstimatedTree.getSize(p),
		}
	end

	local function getItemLayouts(p: number, p2: number, p3)
		collapsedEstimatedTree.fillRange(p, p2, p3)
	end

	local function getIntersectingIndexRange(p: number, p2: number)
		local max = collapsedEstimatedTree.length()
		if max == 0 or p >= p2 then
			currentFirstIndex = nil
			return Types.EMPTY_INDEX_RANGE
		end
		local value, v, v2 = collapsedEstimatedTree.entryAtPrefixSum(p)
		local firstIndex = math.clamp(value, 1, max)
		if value == firstIndex then
			currentFirstIndex = firstIndex
			startOffset = v
			length = v2
		else
			currentFirstIndex = nil
		end
		local lastIndex = math.clamp(collapsedEstimatedTree.indexAtPrefixSum(p2), firstIndex, max)

		if collapsedEstimatedTree.prefixSum(lastIndex) >= p2 then
			lastIndex -= 1
		end
		if lastIndex < firstIndex then
			return Types.EMPTY_INDEX_RANGE
		end
		return { firstIndex = firstIndex, lastIndex = lastIndex }
	end

	local function updateItemMeasurement(data)
		local itemIndex = data.itemIndex
		local itemKey = data.itemKey
		local length = data.length
		if list[itemIndex] ~= itemKey then
			debugLogger(
				"measurement DROPPED key=%s index=%d (index now holds %s)",
				itemKey,
				itemIndex,
				tostring(list[itemIndex])
			)
			return {
				accepted = false,
				geometryChanged = false,
			}
		end

		local entry = dict[itemKey]
		if entry == length then
			return {
				accepted = true,
				geometryChanged = false,
			}
		end
		currentFirstIndex = nil

		if entry == nil then
			addActiveMeasurement(itemKey, length) -- inferred equivalent call
		else
			sum += length - entry
			dict[itemKey] = length
		end

		local geometryChanged = false
		if collapsedEstimatedTree.getSize(itemIndex) ~= length then
			geometryChanged = true
		end
		collapsedEstimatedTree.update(itemIndex, length)

		if estimationPolicy.recordMeasurementAndShouldUpdateEstimates(average()) then -- inferred equivalent call
			geometryChanged = collapsedEstimatedTree.setEstimatedItemLength(math.round(average())) or geometryChanged -- inferred equivalent call
		end

		debugLogger(
			"measurement key=%s index=%d length=%.1f (avg=%.2f, changed=%s)",
			itemKey,
			itemIndex,
			length,
			average(), -- inferred equivalent call
			tostring(geometryChanged)
		)

		return {
			accepted = true,
			geometryChanged = geometryChanged,
		}
	end

	local function requiresItemMeasurement(): boolean
		return true
	end

	local function rebuildFromKeys(list4)
		list = list4

		if FFlagViewRecyclerReact084 then
			collapsedEstimatedTree.buildFromMeasurements(
				#list4,
				function(key)
					return dict[list4[key]]
				end,
				if getEstimatedItemLength ~= nil then function(key)
					return estimates[list4[key]]
				end else nil
			)
		else
			collapsedEstimatedTree.buildFromMeasurements(#list4, function(key)
				return dict[list4[key]]
			end)
		end
	end

	local function applyReset(keys)
		local count = #keys
		local list4 = table.create(count)
		local set2 = {}
		for i = 1, count do
			local key = keys[i]
			if set2[key] ~= nil then
				error(`Layout.measured: duplicate key "{key}"`, 2)
			end
			list4[i] = key
			set2[key] = true
		end

		for k in set2 do
			if set[k] == nil then
				restoreActiveMeasurement(k) -- inferred equivalent call
			end
		end
		for _, item in list do
			if set2[item] == nil then
				detachActiveMeasurement(item) -- inferred equivalent call

				if FFlagViewRecyclerReact084 then
					estimates[item] = nil
				end
			end
		end
		set = set2

		if FFlagViewRecyclerReact084 then
			for k, item in list4 do
				queueEstimate(item, k)
			end
		end
		rebuildFromKeys(list4)
	end

	local function applyInsert(index: number, keys)
		local len = #keys
		local set2 = {}
		for i = 0, len - 1 do
			local key = keys[i + 1]
			if set[key] ~= nil or set2[key] ~= nil then
				error(`Layout.measured: duplicate key "{key}"`, 2)
			end
			set2[key] = true
		end

		if FFlagViewRecyclerReact084 then
			for i, key in keys do
				restoreActiveMeasurement(key) -- inferred equivalent call
				set[key] = true
				queueEstimate(key, index + i - 1)
			end
		else
			for _, key in keys do
				restoreActiveMeasurement(key) -- inferred equivalent call
				set[key] = true
			end
		end

		if collapsedEstimatedTree.prefersIncremental(len) then
			for i, key in keys do
				local index2 = index + i - 1
				table.insert(list, index2, key)
				collapsedEstimatedTree.insert(index2, dict[key])
			end
			return
		end

		local len2 = #list
		local list4 = table.create(len2 + len)
		table.move(list, 1, index - 1, 1, list4)
		for i, key in keys do
			list4[index + i - 1] = key
		end
		table.move(list, index, len2, index + len, list4)
		rebuildFromKeys(list4)
	end

	local function applyRemove(index: number, keys)
		local len = #keys
		for i = index, index + len - 1 do
			local item = list[i]
			assert(item == keys[i - index + 1], "Layout.measured: remove keys do not match current order")
			set[item] = nil
			detachActiveMeasurement(item) -- inferred equivalent call

			if FFlagViewRecyclerReact084 then
				estimates[item] = nil
			end
		end

		if collapsedEstimatedTree.prefersIncremental(len) then
			for _ = 1, len do
				table.remove(list, index)
				collapsedEstimatedTree.remove(index)
			end
			return
		end

		local len2 = #list
		local list4 = table.create(len2 - len)
		table.move(list, 1, index - 1, 1, list4)
		table.move(list, index + len, len2, index, list4)
		rebuildFromKeys(list4)
	end

	local function applyMove(index: number, index2: number, key: string)
		assert(list[index] == key, "Layout.measured: move key does not match current order")
		table.remove(list, index)
		collapsedEstimatedTree.remove(index)
		table.insert(list, index2, key)

		if FFlagViewRecyclerReact084 then
			collapsedEstimatedTree.insert(index2, dict[key], estimates[key])
		else
			collapsedEstimatedTree.insert(index2, dict[key])
		end
	end

	local function applyReorder(keys)
		assert(#keys == #list, "Layout.measured: reorder must contain every active key")
		local set2 = {}
		for _, key in keys do
			assert(set[key] == true and set2[key] == nil, "Layout.measured: reorder must contain every active key once")

			set2[key] = true
		end
		rebuildFromKeys(table.clone(keys))
	end

	local function applyDataSourceChange(data)
		currentFirstIndex = nil
		local flag = true
		if data.type == DataSourceChangeType.Reset then
			applyReset(data.keys)
		elseif data.type == DataSourceChangeType.Insert then
			applyInsert(data.index, data.keys)
		elseif data.type == DataSourceChangeType.Remove then
			applyRemove(data.index, data.keys)
		elseif data.type == DataSourceChangeType.Update then
			flag = false

			if FFlagViewRecyclerReact084 then
				for _, key in data.keys do
					queueEstimate(key, 0)
				end
			end
		elseif data.type == DataSourceChangeType.Move then
			applyMove(data.fromIndex, data.toIndex, data.key)
		elseif data.type == DataSourceChangeType.Reorder then
			applyReorder(data.keys)
		end
		return flag
	end

	local resolveItemEstimates
	if FFlagViewRecyclerReact084 then
		local function readEstimate(p, p2: number)
			local estimatedItemLength = getEstimatedItemLength(p, p2)
			if estimatedItemLength ~= nil then
				assert(
					type(estimatedItemLength) == "number"
						and estimatedItemLength >= 0
						and estimatedItemLength < math.huge,
					"Layout.measured: getEstimatedItemLength must return nil or a finite, non-negative number"
				)
			end

			return estimatedItemLength
		end

		function resolveItemEstimates(callback)
			local len = #list2
			if len == 0 then
				return false
			end
			currentFirstIndex = nil

			local v
			for i = 1, len do
				local item = list2[i]
				if set[item] ~= nil and list[list3[i]] ~= item then
					v = v or {}
					v[item] = 0
				end
			end
			if v ~= nil then
				for k, item in list do
					if v[item] ~= nil then
						v[item] = k
					end
				end
			end

			local flag = not collapsedEstimatedTree.prefersIncremental(len)
			local v2 = false
			for i = 1, len do
				local item = list2[i]
				if set[item] ~= nil then
					local v3 = if v ~= nil and v[item] ~= nil then v[item] else list3[i]
					local estimate = readEstimate(callback(v3), v3)

					if flag then
						v2 = v2 or estimates[item] ~= estimate and dict[item] == nil
					else
						v2 = collapsedEstimatedTree.setItemEstimate(v3, estimate) or v2
					end

					estimates[item] = estimate
				end
			end
			table.clear(list2)
			table.clear(list3)
			if flag then
				rebuildFromKeys(list)
			end
			return v2
		end
	end

	return {
		getItemCount = getItemCount,
		getContentLength = getContentLength,
		getIntersectingIndexRange = getIntersectingIndexRange,
		expandIndexRange = function(p, p2, p3)
			return staticParts.expandItemRange(p, p2, p3 or p2, collapsedEstimatedTree.length())
		end,
		getItemLayout = getItemLayout,
		getItemLayouts = getItemLayouts,
		updateItemMeasurement = updateItemMeasurement,
		requiresItemMeasurement = requiresItemMeasurement,
		isItemMeasured = function(key): boolean
			local item = list[key]
			return item ~= nil and dict[item] ~= nil
		end,
		applyDataSourceChange = applyDataSourceChange,
		resolveItemEstimates = if FFlagViewRecyclerReact084
			then (if getEstimatedItemLength ~= nil then resolveItemEstimates else nil)
			else nil,

		setViewportCrossAxisLength = staticParts.geometryUnchanged,
		stackedSpacing = function(): number
			return 0
		end,
		destroy = function() end,
	}
end

return measured