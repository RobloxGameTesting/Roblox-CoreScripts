local DwellTracker = require(script.Parent.DwellTracker)
local GameDwellItem = require(script.Parent.GameDwellItem)

local function viewArrays()
	return {
		universeIds = {},
		viewUuids = {},
		absPositions = {},
		topicDataPositions = {},
		rowsOnPage = {},
		itemComponentTypes = {},
		adFlags = {},
		sampledStartTimestampsMs = {},
		precedingScanGapsMs = {},
		positionsInRows = {},
		rows = {},
	}
end

local function appendView(data, data2)
	local item = data2.item
	table.insert(data.universeIds, tostring(item.universeId))
	table.insert(data.viewUuids, data2.uuid)
	table.insert(data.absPositions, tostring(item.cell))
	table.insert(data.topicDataPositions, tostring(item.rank))
	table.insert(data.rowsOnPage, tostring(item.rowOnPage))
	table.insert(data.itemComponentTypes, item.componentType)
	table.insert(data.adFlags, tostring(item.adFlag))
	table.insert(data.sampledStartTimestampsMs, tostring(data2.startTimestamp))
	table.insert(data.precedingScanGapsMs, tostring(data2.precedingGap))
	table.insert(data.positionsInRows, tostring(item.positionInRow))
	table.insert(data.rows, tostring(item.row))
end

local function join(p, items)
	local clone = table.clone(p)
	for k, list in items do
		clone[k] = table.concat(list, ",")
	end
	return clone
end

local function starts(p, items)
	local viewArrays2 = viewArrays()
	for _, item in items do
		appendView(viewArrays2, item)
	end
	return join(p, viewArrays2)
end

local function ends(p, items)
	local viewArrays2 = viewArrays()
	viewArrays2.sampledEndTimestampsMs = {}
	viewArrays2.dwellTimesMs = {}
	viewArrays2.lastPresentOffsetsMs = {}
	viewArrays2.visibleSampleCounts = {}
	viewArrays2.maxObservationGapsMs = {}
	viewArrays2.endReasons = {}
	for _, item in items do
		local view = item.view
		appendView(viewArrays2, view)
		table.insert(viewArrays2.sampledEndTimestampsMs, tostring(item.timestamp))
		table.insert(viewArrays2.dwellTimesMs, tostring(item.duration))
		table.insert(viewArrays2.lastPresentOffsetsMs, tostring(view.lastPresent - view.start))
		table.insert(viewArrays2.visibleSampleCounts, tostring(view.count))
		table.insert(viewArrays2.maxObservationGapsMs, tostring(view.maxGap))
		table.insert(viewArrays2.endReasons, item.reason)
	end
	return join(p, viewArrays2)
end

return {
	starts = starts,
	ends = ends,
}