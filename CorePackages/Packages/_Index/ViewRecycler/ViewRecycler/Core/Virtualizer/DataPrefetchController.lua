local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local DataPrefetch = require(ViewRecycler.Core.DataPrefetch)
local ItemSequence = require(ViewRecycler.Core.Virtualizer.ItemSequence)
local Types = require(ViewRecycler.Core.Types)

local v = table.freeze({})
local v2 = table.freeze({
	startItems = 0,
	endItems = 0,
})

local function sameRange(range, range2): boolean -- 1 equivalent call inferred from this helper
	return range.firstIndex == range2.firstIndex and range.lastIndex == range2.lastIndex
end

local function sameOptions(a, b): boolean -- 2 equivalent calls inferred from this helper
	return a.startItems == b.startItems and a.endItems == b.endItems
end

local function createDataPrefetchController(p)
	local flag = false
	local itemSequence
	local v3 = DataPrefetch.resolve(p)
	local byEdge = {}

	local function createRequest(edge, range)
		local v = { range = table.freeze(range) }
		byEdge[edge] = v
		return table.freeze({
			edge = edge,
			range = v.range,
			isCurrent = function(): boolean
				return not flag and byEdge[edge] == v
			end,
		})
	end

	local function desiredRange(p, lastIndex: number, mountedRange, p2)
		local items = if p == DataPrefetch.Edge.Start then p2.startItems else p2.endItems
		if items == 0 then
			return nil
		end
		local v
		if p == DataPrefetch.Edge.Start then
			v = {
				firstIndex = math.max(1, mountedRange.firstIndex - items),
				lastIndex = mountedRange.firstIndex - 1,
			}
		else
			v = {
				firstIndex = mountedRange.lastIndex + 1,
				lastIndex = math.min(lastIndex, mountedRange.lastIndex + items),
			}
		end
		return if Types.isIndexRangeEmpty(v) then nil else v
	end

	local function reconcileEdge(edge, range, list)
		local entry = byEdge[edge]
		if range == nil then
			byEdge[edge] = nil
		elseif entry == nil or not sameRange(entry.range, range) then -- inferred equivalent call
			list = list or {}
			table.insert(list, createRequest(edge, range))
		end
		return list
	end

	local function reconcile(data)
		assert(not flag, "DataPrefetchController: cannot reconcile after destroy")
		local options = data.options
		local startItems = if options == nil then 0 else options.startItems or 0
		local endItems = if options == nil then 0 else options.endItems or 0
		if startItems == 0 and endItems == 0 then
			if itemSequence ~= data.itemSequence or not sameOptions(v3, v2) then -- inferred equivalent call
				table.clear(byEdge)
			end
			itemSequence = data.itemSequence
			v3 = v2
			return v
		end

		local resolved = DataPrefetch.resolve(data.options)
		local mountedRange = data.mountedRange
		local itemCount = if Types.isIndexRangeEmpty(mountedRange) then 0 else data.itemSequence.getItemCount()
		local range
		local range2
		if not Types.isIndexRangeEmpty(mountedRange) then
			range = desiredRange(DataPrefetch.Edge.Start, itemCount, mountedRange, resolved)
			range2 = desiredRange(DataPrefetch.Edge.End, itemCount, mountedRange, resolved)
		end

		if itemSequence ~= data.itemSequence or not sameOptions(v3, resolved) then -- inferred equivalent call
			table.clear(byEdge)
		end
		itemSequence = data.itemSequence
		v3 = resolved

		local result = reconcileEdge(DataPrefetch.Edge.Start, range, nil)
		result = reconcileEdge(DataPrefetch.Edge.End, range2, result)
		return result or v
	end

	return {
		reconcile = reconcile,
		destroy = function()
			if flag then
				return
			end
			flag = true
			table.clear(byEdge)
		end,
	}
end

return createDataPrefetchController