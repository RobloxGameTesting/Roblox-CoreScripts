local HttpService = game:GetService("HttpService")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Cryo = require(parent.Cryo)
local HttpClient = require(parent.HttpClient)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local fetchUniverseSearch = require(script.Parent.fetchUniverseSearch)
local UniverseSearchStoreTypes = require(script.Parent.UniverseSearchStoreTypes)

local function paramsKey(value): string -- 4 equivalent calls inferred from this helper
	return HttpService:JSONEncode(value)
end

local function createUniverseSearchStore(options)
	local options2 = options or {}

	local valuesByKey = {}
	local dict = {}
	local values = {}

	local function applyItemPatches(data)
		local data2 = data.data
		if data2 == nil or next(values) == nil then
			return data
		end

		local flag = false
		local data3 = table.create(#data2)
		for k, v in data2 do
			local value = values[v.id]
			if value ~= nil then
				flag = true
				data3[k] = Cryo.Dictionary.join(v, value)
			else
				data3[k] = v
			end
		end

		if not flag then
			return data
		end

		return Cryo.Dictionary.join(data, { data = data3 })
	end

	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		fetchFn = function(key: string, _)
			local value = valuesByKey[key]
			return fetchUniverseSearch(value, { network = options2.network, baseUrl = options2.baseUrl }):andThen(applyItemPatches)
		end,
	})

	local function getSearch(value)
		local paramsKey2 = paramsKey(value) -- inferred equivalent call
		valuesByKey[paramsKey2] = value
		return dataResolver.getCachedItem(paramsKey2)
	end

	local function fetchSearch(value)
		local paramsKey2 = paramsKey(value) -- inferred equivalent call
		valuesByKey[paramsKey2] = value
		return dataResolver.fetchItem(paramsKey2)
	end

	local function refreshSearch(value)
		local paramsKey2 = paramsKey(value) -- inferred equivalent call
		valuesByKey[paramsKey2] = value
		local v = (dict[paramsKey2] or 0) + 1
		dict[paramsKey2] = v
		dataCache.resetFailedItem(paramsKey2)

		return fetchUniverseSearch(value, { network = options2.network, baseUrl = options2.baseUrl }):andThen(applyItemPatches)
			:andThen(function(p)
				if dict[paramsKey2] == v then
					dataCache.replaceItem(paramsKey2, p)
				end
				return p
			end)
			:catch(function(message)
				if dict[paramsKey2] == v then
					dataCache.markItemsAsFailed({ paramsKey2 })
				end
				error(message)
			end)
	end

	local function getAndFetchSearch(value)
		local paramsKey2 = paramsKey(value) -- inferred equivalent call
		valuesByKey[paramsKey2] = value
		return dataResolver.getAndFetchItem(paramsKey2)
	end

	local function updateSearchItem(key: number, p)
		values[key] = Cryo.Dictionary.join(values[key] or {}, p)

		for k in valuesByKey do
			local cachedItem = dataResolver.getCachedItem(k)
			local data = cachedItem.data(false)
			if data == nil then
				continue
			end

			local result = applyItemPatches(data)
			if result ~= data then
				dataCache.updateItem(k, result)
			end
		end
	end

	local function invalidateAll()
		valuesByKey = {}
		dict = {}
		dataResolver.clear()
	end

	local function dispose()
		valuesByKey = {}
		dict = {}
		values = {}
		dataResolver.dispose()
	end

	return {
		getSearch = getSearch,
		fetchSearch = fetchSearch,
		refreshSearch = refreshSearch,
		getAndFetchSearch = getAndFetchSearch,
		updateSearchItem = updateSearchItem,
		invalidateAll = invalidateAll,
		dispose = dispose,
	}
end

return createUniverseSearchStore