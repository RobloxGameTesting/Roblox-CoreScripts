local function readInputValue(input_data) -- 2 equivalent calls inferred from this helper
	local kind = if input_data ~= nil then input_data.kind else nil
	return if kind ~= nil then kind.value else nil
end

local function isFeed(inputValue): boolean -- 1 equivalent call inferred from this helper
	return type(inputValue) == "table" and type(inputValue.entry_map) == "table"
end

local keys = { "universe_items", "game_items", "song_items", "event_items", "user_items", "items", "cards" }

local function hasItemList(inputValue): boolean -- 1 equivalent call inferred from this helper
	for _, key in keys do
		if type(inputValue[key]) == "table" then
			return true
		end
	end
	return false
end

local function hasSortId(inputValue): boolean -- 1 equivalent call inferred from this helper
	local sort_id = inputValue.sort_id
	return sort_id ~= nil and sort_id ~= ""
end

local function readPoolId(inputValue) -- 2 equivalent calls inferred from this helper
	local pool_id = inputValue.pool_id
	return if type(pool_id) == "string" and pool_id ~= "" then pool_id else nil
end

local function readSortId(p: string, inputValue): string -- 1 equivalent call inferred from this helper
	local sort_id = inputValue.sort_id
	if sort_id ~= nil and sort_id ~= "" then
		return tostring(sort_id)
	end
	return p
end

local function countSortItems(inputValue, inputValue2, dict, sortId: string)
	local poolId = readPoolId(inputValue) -- inferred equivalent call
	if poolId ~= nil then
		local text = `{sortId}/{poolId}`
		if dict[text] then
			return 0
		end
		dict[text] = true
		local content_pools = inputValue2.content_pools
		local content_pool = if type(content_pools) == "table" then content_pools[poolId] else nil
		local items = if type(content_pool) == "table" then content_pool.items else nil
		return if type(items) == "table" then #items else 0
	end
	local sum = 0
	for _, key in keys do
		local entry = inputValue[key]
		if type(entry) == "table" then
			sum += #entry
		end
	end
	return sum
end

local function buildHomeFeedStats(p)
	local homeFeedStats = {}
	if type(p) ~= "table" then
		return homeFeedStats
	end
	local v = {}
	for _, page_entry in p.page_entries or {} do
		local inputValue = readInputValue(page_entry.input_data) -- inferred equivalent call
		if not isFeed(inputValue) then -- inferred equivalent call
			continue
		end

		for position, v2 in inputValue.entry_order or {} do
			local entry = inputValue.entry_map[v2]
			if entry == nil then
				continue
			end
			local inputValue2 = readInputValue(entry.input_data) -- inferred equivalent call
			if type(inputValue2) ~= "table" then
				continue
			end

			local hasPoolId = readPoolId(inputValue2) ~= nil or hasItemList(inputValue2) -- inferred equivalent call
			if not hasPoolId and not hasSortId(inputValue2) then -- inferred equivalent call
				continue
			end

			local sortId = readSortId(v2, inputValue2) -- inferred equivalent call
			local itemCount = if hasPoolId then countSortItems(inputValue2, inputValue, v, sortId) else nil
			local homeFeedStat = homeFeedStats[sortId]
			if homeFeedStat == nil then
				homeFeedStats[sortId] = { itemCount = itemCount, position = position }
			elseif itemCount ~= nil then
				homeFeedStat.itemCount = (homeFeedStat.itemCount or 0) + itemCount
			end
		end
	end
	return homeFeedStats
end

return buildHomeFeedStats