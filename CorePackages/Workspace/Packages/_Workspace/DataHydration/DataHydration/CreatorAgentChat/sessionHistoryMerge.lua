local types = require(script.Parent.types)

local function getSequenceId(p) -- 3 equivalent calls inferred from this helper
	local sequenceId = p.sequenceId
	return if typeof(sequenceId) == "number" and sequenceId >= 0 then sequenceId else nil
end

local function mergeHistoryIntoMap(bySequenceId, items, bySequenceId2)
	for _, item in items do
		local sequenceId = getSequenceId(item) -- inferred equivalent call
		if sequenceId ~= nil and bySequenceId2[sequenceId] == nil then
			bySequenceId[sequenceId] = item
		end
	end
end

local function orderMergedHistoryItems(p, items)
	local clone = table.clone(p)
	for k, item in items do
		clone[k] = item
	end

	local result = {}
	for _, v in clone do
		table.insert(result, v)
	end

	table.sort(result, function(a, b): boolean
		local sequenceId = getSequenceId(a) or -1 -- inferred equivalent call
		local sequenceId2 = getSequenceId(b) or -1 -- inferred equivalent call

		return sequenceId < sequenceId2
	end)

	return result
end

local function ingestOverlayUpdate(bySequenceId, _, p, sequenceId: number): boolean
	if typeof(sequenceId) ~= "number" or sequenceId < 0 then
		return false
	end

	local clone = table.clone(p)
	clone.sequenceId = sequenceId
	bySequenceId[sequenceId] = clone
	return true
end

return {
	mergeHistoryIntoMap = mergeHistoryIntoMap,
	orderMergedHistoryItems = orderMergedHistoryItems,
	ingestOverlayUpdate = ingestOverlayUpdate,
}