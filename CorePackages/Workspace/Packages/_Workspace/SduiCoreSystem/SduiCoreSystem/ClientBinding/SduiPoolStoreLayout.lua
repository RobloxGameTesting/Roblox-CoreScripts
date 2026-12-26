local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent

local CollectionViews = require(parent.CollectionViews)
local tutils = require(parent.tutils)

local SduiPoolStoreTypes = require(SduiCoreSystem.ClientBinding.SduiPoolStoreTypes)

local v = table.freeze({})

local function getSpanConfigAt(dict, key: number)
	local entry = dict[key]
	if entry == nil then
		return nil
	end
	local colSpan = entry.colSpan or 1
	local rowSpan = entry.rowSpan or 1
	local alignmentType = entry.alignmentType
	local minRowPadding = entry.minRowPadding or 0
	if colSpan == 1 and rowSpan == 1 and alignmentType == nil and minRowPadding == 0 then
		return nil
	end
	return {
		colSpan = colSpan,
		rowSpan = rowSpan,
		alignmentType = alignmentType,
		minRowPadding = minRowPadding,
	}
end

local function makePoolGetSpanConfig(p)
	return function(_, p2: number)
		return getSpanConfigAt(p, p2)
	end
end

local function layoutToCells(realIndexes, count: number, byRealIndex, p)
	if realIndexes == nil then
		return v, 0
	end
	local maxIndex = 0
	for i in realIndexes do
		if i > maxIndex then
			maxIndex = i
		end
	end
	if maxIndex == 0 then
		return v, 0
	end
	local result = {}
	for i = 1, maxIndex do
		local realIndex = realIndexes[i] or {}
		for j = 1, count do
			local realIndex2 = realIndex[j]
			if realIndex2 ~= nil and realIndex2 > 0 then
				table.insert(result, {
					item = byRealIndex[realIndex2],
					realIndex = realIndex2,
					spanOverride = if p ~= nil then getSpanConfigAt(p, realIndex2) else nil,
				})
			else
				table.insert(result, {})
			end
		end
	end
	return result, maxIndex
end

local function cellsEqual(list, list2): boolean
	if list == list2 then
		return true
	end
	if list == nil or list2 == nil then
		return false
	end
	if #list ~= #list2 then
		return false
	end
	for k, item in list do
		if not tutils.shallowEqual(item, list2[k]) then
			return false
		end
	end
	return true
end

return {
	EMPTY_CELLS = v,
	getSpanConfigAt = getSpanConfigAt,
	makePoolGetSpanConfig = makePoolGetSpanConfig,
	layoutToCells = layoutToCells,
	cellsEqual = cellsEqual,
}