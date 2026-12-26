local dict = {
	View = { ids = "signal_view_item_ids", values = "signal_view_duration_seconds" },
	AddReaction = { ids = "signal_add_reaction_item_ids", values = "signal_add_reaction_values" },
	RemoveReaction = { ids = "signal_remove_reaction_item_ids", values = "signal_remove_reaction_values" },
	AddFollow = { ids = "signal_add_follow_item_ids", values = nil },
	RemoveFollow = { ids = "signal_remove_follow_item_ids", values = nil },
	Share = { ids = "signal_share_item_ids", values = nil },
	Report = { ids = "signal_report_item_ids", values = nil },
	Join = {
		ids = "signal_join_item_ids",
		values = nil,
	},
}

local class = {}
class.__index = class

local function createSignalTracker()
	return setmetatable({
		_payload = {},
		_counts = {},
		_totalCount = 0,
	}, class)
end

function class:recordSignal(p: string, key: string, value: string?)
	local entry = dict[key]
	if entry == nil then
		return
	end

	local payload = self._payload
	local counts = self._counts

	local ids = entry.ids
	local list = payload[ids]
	if not list then
		list = {}
		payload[ids] = list
	end

	local values = entry.values
	local list2 = if values then payload[values] else nil
	if values and not list2 then
		list2 = {}
		payload[values] = list2
	end

	local count = counts[ids] or 0
	if count >= 25 then
		table.remove(list, 1)
		if list2 then
			table.remove(list2, 1)
		end
	else
		counts[ids] = count + 1
		self._totalCount += 1
	end

	table.insert(list, p)
	if list2 then
		table.insert(list2, value or "")
	end
end

function class:getSignalsPayload()
	if self._totalCount == 0 then
		return nil
	end
	return self._payload
end

function class:getSignalCount()
	return self._totalCount
end

return createSignalTracker