local CatalogNetworking = script:FindFirstAncestor("CatalogNetworking")
local parent = CatalogNetworking.Parent

local Signals = require(parent.Signals)
local Promise = require(parent.Promise)
local Dash = require(parent.Dash)

local Types = require(CatalogNetworking.Types)
local fetchPurchaseDetails = require(CatalogNetworking.networkRequests.fetchPurchaseDetails)

local signal, fn = Signals.createSignal({})

local function mergeResponse(p)
	if p and p.look and p.look.items then
		local clone = table.clone(signal(false))
		for _, item in p.look.items do
			clone[tostring(item.id)] = item
		end
		fn(clone)
	end
	return p
end

local function fetchAndCache(p, p2)
	local result = signal(false)
	local filtered = Dash.filter(p2, function(p)
		return not result[tostring(p.id)]
	end)
	if #filtered == 0 then
		return Promise.resolve()
	end
	return fetchPurchaseDetails(p, filtered):andThen(mergeResponse)
end

local function fetchAll(a, b)
	return fetchPurchaseDetails(a, b):andThen(mergeResponse)
end

local function getItem(key: string)
	return signal(false)[key]
end

local function clear()
	fn({})
end

local function markItemsOwned(items)
	local clone = table.clone(signal(false))
	for _, item in items do
		if clone[item] then
			local clone2 = table.clone(clone[item])
			clone2.quantityOwned = (clone2.quantityOwned or 0) + 1
			clone2.isPurchasable = false
			clone[item] = clone2
		end
	end
	fn(clone)
end

return {
	getCache = signal,
	fetchAndCache = fetchAndCache,
	fetchAll = fetchAll,
	getItem = getItem,
	clear = clear,
	markItemsOwned = markItemsOwned,
}