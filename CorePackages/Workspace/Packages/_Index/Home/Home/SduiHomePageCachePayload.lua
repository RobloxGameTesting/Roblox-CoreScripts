local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local HomeOmniFeedCache = require(parent.DiscoveryUtils).HomeOmniFeedCache
local getSduiTemplateStore = require(parent.SduiSharedUtilities).getSduiTemplateStore

local FFlagSduiUniverseItemConnectionsPlayed = require(parent.SharedFlags).FFlagSduiUniverseItemConnectionsPlayed

local dict = {
	universe = { "player_count" },
}

local keys = if FFlagSduiUniverseItemConnectionsPlayed
	then {
		"connection_played_display_name",
		"connection_played_num_others",
		"connection_played_total_count",
	}
	else nil

local function cloneMessage(message) -- 13 equivalent calls inferred from this helper
	return table.clone(message)
end

local function readInputValue(input) -- 5 equivalent calls inferred from this helper
	local kind = if input ~= nil then input.kind else nil
	return if kind ~= nil then kind.value else nil
end

local function replaceInputValue(input_data, message) -- 2 equivalent calls inferred from this helper
	local message2 = cloneMessage(input_data) -- inferred equivalent call
	message2.kind = { type = input_data.kind.type, value = message }
	return message2
end

local function isFeed(inputValue): boolean -- 2 equivalent calls inferred from this helper
	return type(inputValue) == "table" and type(inputValue.entry_map) == "table"
end

local function itemListFields(inputValue)
	local keys = {}
	for key, item in inputValue do
		if type(item) == "table" and #item > 0 and type(item[1]) == "table" then
			table.insert(keys, key)
		end
	end
	table.sort(keys)
	return keys
end

local function readPoolId(inputValue) -- 2 equivalent calls inferred from this helper
	local pool_id = inputValue.pool_id
	return if type(pool_id) == "string" and pool_id ~= "" then pool_id else nil
end

local function hasViewerScopedItemField(dict): boolean -- 1 equivalent call inferred from this helper
	for _, key in keys do
		if dict[key] ~= nil then
			return true
		end
	end
	return false
end

local function clearViewerFields(p) -- 2 equivalent calls inferred from this helper
	if not hasViewerScopedItemField(p) then -- inferred equivalent call
		return p
	end
	local message = cloneMessage(p) -- inferred equivalent call
	for _, key in keys do
		message[key] = nil
	end
	return message
end

local function clearItemViewerFields(item)
	if type(item) ~= "table" then
		return item
	end
	local kind = item.kind
	if type(kind) ~= "table" or type(kind.value) ~= "table" then
		return clearViewerFields(item) -- inferred equivalent call
	end
	local value = clearViewerFields(kind.value) -- inferred equivalent call
	if value == kind.value then
		return item
	end
	local message = cloneMessage(item) -- inferred equivalent call
	message.kind = { type = kind.type, value = value }
	return message
end

local function takeItems(list, p: number)
	local result = {}
	if list == nil then
		return result
	end
	for i = 1, math.min(#list, p) do
		result[i] = if FFlagSduiUniverseItemConnectionsPlayed then clearItemViewerFields(list[i]) else list[i]
	end
	return result
end

local function readSortId(p: string, inputValue): string -- 2 equivalent calls inferred from this helper
	local sort_id = inputValue.sort_id
	if sort_id ~= nil and sort_id ~= "" then
		return tostring(sort_id)
	end

	warn(`Home SDUI cache entry "{p}" has no sort_id; using its identifier`)
	return p
end

local function collectReferencedKeys(message, dict)
	local typeName = type(message)
	if typeName == "table" then
		for _, value in message do
			collectReferencedKeys(value, dict)
		end
	elseif typeName == "string" or typeName == "number" then
		dict[tostring(message)] = true
	end
end

local function filterOrder(items, entry_map)
	local result = {}
	if items == nil then
		return result
	end
	for _, item in items do
		if entry_map[item] ~= nil then
			table.insert(result, item)
		end
	end
	return result
end

local function filterOrderMap(entry_order_map, entry_map)
	local messages = {}
	if entry_order_map == nil then
		return messages
	end
	for k, item in entry_order_map do
		local items = filterOrder(item.items, entry_map)
		if #items > 0 then
			local message = cloneMessage(item) -- inferred equivalent call
			message.items = items
			messages[k] = message
		end
	end
	return messages
end

local function pruneFeed(inputValue, topicIdToNumCacheItems)
	local entry_map = {}
	local content_pools = {}

	local list = {}
	local set = {}
	if inputValue.entry_order ~= nil then
		for _, v in inputValue.entry_order do
			if not set[v] then
				set[v] = true
				table.insert(list, v)
			end
		end
	end
	local keys = {}
	for key in inputValue.entry_map do
		if not set[key] then
			set[key] = true
			table.insert(keys, key)
		end
	end
	table.sort(keys)
	for _, key in keys do
		table.insert(list, key)
	end

	for _, item in list do
		local entry = inputValue.entry_map[item]
		if entry == nil then
			continue
		end
		local inputValue2 = readInputValue(entry.input_data) -- inferred equivalent call
		if type(inputValue2) ~= "table" then
			continue
		end
		local poolId = readPoolId(inputValue2) -- inferred equivalent call
		local result = itemListFields(inputValue2)

		if poolId == nil and #result == 0 then
			continue
		end
		local topicIdToNumCacheItem = topicIdToNumCacheItems[readSortId(item, inputValue2)] -- inferred equivalent call
		if topicIdToNumCacheItem == nil then
			continue
		end
		local message = cloneMessage(inputValue2) -- inferred equivalent call
		if poolId ~= nil then
			local content_pool = (inputValue.content_pools or {})[poolId]
			if content_pool == nil then
				continue
			end

			if content_pools[poolId] == nil then
				local message2 = cloneMessage(content_pool) -- inferred equivalent call
				message2.items = takeItems(
					content_pool.items,
					math.max(topicIdToNumCacheItem.cap - topicIdToNumCacheItem.count, 0)
				)
				topicIdToNumCacheItem.count += #message2.items
				content_pools[poolId] = message2
			end
		else
			for _, key in result do
				local result2 = takeItems(
					inputValue2[key],
					math.max(topicIdToNumCacheItem.cap - topicIdToNumCacheItem.count, 0)
				)
				topicIdToNumCacheItem.count += #result2
				message[key] = result2
			end
		end
		local message2 = cloneMessage(entry) -- inferred equivalent call
		message2.input_data = replaceInputValue(entry.input_data, message) -- inferred equivalent call
		entry_map[item] = message2
	end

	if next(entry_map) == nil then
		return nil
	end
	local message = cloneMessage(inputValue) -- inferred equivalent call
	message.entry_map = entry_map

	if inputValue.content_pools ~= nil then
		message.content_pools = content_pools
	end
	if inputValue.entry_order ~= nil then
		message.entry_order = filterOrder(inputValue.entry_order, entry_map)
	end
	if inputValue.entry_order_map ~= nil then
		message.entry_order_map = filterOrderMap(inputValue.entry_order_map, entry_map)
	end
	return message
end

local function pruneHydration(hydration_data, dict2)
	if hydration_data == nil then
		return nil
	end
	local message = cloneMessage(hydration_data) -- inferred equivalent call
	for k, item in hydration_data do
		if type(item) ~= "table" then
			continue
		end

		local keys = dict[k]
		local messages = {}
		for k2, v in item do
			if type(v) == "table" and dict2[tostring(k2)] then
				local message2 = cloneMessage(v) -- inferred equivalent call
				if keys ~= nil then
					for _, key in keys do
						message2[key] = nil
					end
				end
				messages[k2] = message2
			end
		end
		message[k] = messages
	end
	return message
end

local function fillMissingTemplatesFromStore(message)
	local sduiTemplateStore = getSduiTemplateStore()
	local cachedRobloxComponentToTemplateId = sduiTemplateStore.getCachedRobloxComponentToTemplateId(AppPage.Home)
	if next(cachedRobloxComponentToTemplateId) == nil then
		return
	end

	local message2 = cloneMessage(message.templates or {}) -- inferred equivalent call
	local ServiceContractsProto = require(parent.ServiceContractsProto)
	local templateEntry = ServiceContractsProto.apppageplatform.shared.template_entry.TemplateEntry

	for roblox_component, v in cachedRobloxComponentToTemplateId do
		if message2[v] ~= nil then
			continue
		end
		local template = sduiTemplateStore.getTemplate(v)
		if template ~= nil then
			message2[v] = templateEntry.new({
				template = template,
				roblox_component = roblox_component,
			})
		end
	end

	message.templates = message2
end

local function buildSduiHomePageCachePayload(p)
	local topicIdToNumCacheItems = HomeOmniFeedCache.getTopicIdToNumCacheItems()
	local v = {}
	local page_entries = {}

	for _, page_entry in p.page_entries or {} do
		local inputValue = readInputValue(page_entry.input_data) -- inferred equivalent call
		if not isFeed(inputValue) then -- inferred equivalent call
			continue
		end

		local message = pruneFeed(inputValue, topicIdToNumCacheItems)
		if message ~= nil then
			local message2 = cloneMessage(page_entry) -- inferred equivalent call
			message2.input_data = replaceInputValue(page_entry.input_data, message) -- inferred equivalent call
			table.insert(page_entries, message2)
			collectReferencedKeys(message2, v)
		end
	end

	if #page_entries == 0 then
		return nil
	end
	local message = cloneMessage(p) -- inferred equivalent call
	message.page_entries = page_entries
	message.hydration_data = pruneHydration(p.hydration_data, v)

	message.request_id = ""
	fillMissingTemplatesFromStore(message)
	return message
end

local function serializeSduiHomePageCache(object)
	local ServiceContractsProto = require(parent.ServiceContractsProto)
	return ServiceContractsProto.proto.json.serializeBuffer(object:encode())
end

local function deserializeSduiHomePageCache(cachedSduiHomePageData: string?) -- 1 equivalent call inferred from this helper
	if cachedSduiHomePageData == nil then
		return nil
	end

	local ServiceContractsProto = require(parent.ServiceContractsProto)
	local deserializedBuffer = ServiceContractsProto.proto.json.deserializeBuffer(cachedSduiHomePageData)
	return ServiceContractsProto.apppageplatform.home.home_page.HomePageResponse.decode(deserializedBuffer)
end

local function getSduiHomePageItemsForSortId(p: string)
	local result = deserializeSduiHomePageCache(HomeOmniFeedCache.getCachedSduiHomePageData()) -- inferred equivalent call
	if result == nil then
		return nil
	end

	for _, page_entry in result.page_entries do
		local inputValue = readInputValue(page_entry.input_data) -- inferred equivalent call
		if not isFeed(inputValue) then -- inferred equivalent call
			continue
		end

		for k, v in inputValue.entry_map do
			local inputValue2 = readInputValue(v.input_data) -- inferred equivalent call
			if type(inputValue2) == "table" then
				local poolId = readPoolId(inputValue2) -- inferred equivalent call
				local result2 = itemListFields(inputValue2)
				if (poolId ~= nil or #result2 ~= 0) and readSortId(k, inputValue2) == p then -- inferred equivalent call
					if poolId == nil then
						return inputValue2[result2[1]]
					end

					local inputValues = {}
					for _, item in ((inputValue.content_pools or {})[poolId] or {}).items or {} do
						local inputValue3 = readInputValue(item) -- inferred equivalent call
						if inputValue3 ~= nil then
							table.insert(inputValues, inputValue3)
						end
					end
					return inputValues
				end
			end
		end
	end
	return nil
end

return {
	buildSduiHomePageCachePayload = buildSduiHomePageCachePayload,
	serializeSduiHomePageCache = serializeSduiHomePageCache,
	deserializeSduiHomePageCache = deserializeSduiHomePageCache,
	getSduiHomePageItemsForSortId = getSduiHomePageItemsForSortId,
}