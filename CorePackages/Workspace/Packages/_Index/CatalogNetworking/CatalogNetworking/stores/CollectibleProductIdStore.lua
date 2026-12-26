local CatalogNetworking = script:FindFirstAncestor("CatalogNetworking")
local parent = CatalogNetworking.Parent

local Signals = require(parent.Signals)
local Promise = require(parent.Promise)

local fetchCollectibleProductIds = require(CatalogNetworking.networkRequests.fetchCollectibleProductIds)

local signal, fn = Signals.createSignal({})

local function fetchAndCache(p, items)
	local result = signal(false)
	local list = {}
	for _, item in items do
		if not result[item] then
			table.insert(list, item)
		end
	end
	if #list == 0 then
		return Promise.resolve()
	end

	return fetchCollectibleProductIds(p, list):andThen(function(items)
		local clone = table.clone(signal(false))
		for _, item in items do
			clone[item.collectibleItemId] = {
				productId = item.collectibleProductId,
				resaleProductId = item.resaleProductId,
			}
		end
		fn(clone)
	end)
end

local function getProductId(key: string)
	local entry = signal(false)[key]
	return if entry then entry.productId else nil
end

local function getResaleProductId(key: string)
	local entry = signal(false)[key]
	return if entry then entry.resaleProductId else nil
end

local function clear()
	fn({})
end

return {
	getCache = signal,
	fetchAndCache = fetchAndCache,
	getProductId = getProductId,
	getResaleProductId = getResaleProductId,
	clear = clear,
}