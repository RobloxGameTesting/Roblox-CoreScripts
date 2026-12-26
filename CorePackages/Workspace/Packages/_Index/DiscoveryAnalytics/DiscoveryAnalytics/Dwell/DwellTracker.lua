local function new(data)
	local valuesByKey = {}
	local lastTime

	local function finish(view, reason: string, now: number, timestamp: number) -- 2 equivalent calls inferred from this helper
		view.maxGap = math.max(view.maxGap, now - view.lastPresent)
		return { view = view, timestamp = timestamp, duration = now - view.start, reason = reason }
	end

	local function sample(cells)
		local now = data.now()
		local startTimestamp = data.wallNow()
		local identitySet = {}
		local list = {}
		local list2 = {}
		for _, cell in cells do
			local item = data.getItem(cell)
			if not item then
				continue
			end
			local identity = data.identity(item)
			if identitySet[identity] then
				continue
			end
			identitySet[identity] = true
			local value = valuesByKey[identity]
			if value then
				value.maxGap = math.max(value.maxGap, now - value.lastPresent)
				value.lastPresent = now
				value.count += 1
				value.cell = cell
			else
				local v = {
					item = item,
					cell = cell,
					uuid = data.newUuid(),
					start = now,
					startTimestamp = startTimestamp,
					precedingGap = if lastTime then now - lastTime else -1,
					lastPresent = now,
					count = 1,
					maxGap = 0,
				}
				valuesByKey[identity] = v
				table.insert(list, v)
			end
		end
		for k, view in valuesByKey do
			if not identitySet[k] then
				local item = data.getItem(view.cell)
				local reason = item and data.identity(item) ~= k and "identityChanged" or "notVisible"
				table.insert(list2, finish(view, reason, now, startTimestamp)) -- inferred equivalent call
				valuesByKey[k] = nil
			end
		end
		lastTime = now
		if #list2 > 0 then
			data.sendEnds(list2)
		end
		if #list > 0 then
			data.sendStarts(list)
		end
	end

	local function close(reason: string)
		local list = {}
		local now = data.now()
		local timestamp = data.wallNow()
		for _, view in valuesByKey do
			table.insert(list, finish(view, reason, now, timestamp)) -- inferred equivalent call
		end
		table.clear(valuesByKey)
		lastTime = nil
		if #list > 0 then
			data.sendEnds(list)
		end
	end

	return {
		sample = sample,
		close = close,
	}
end

return { new = new }