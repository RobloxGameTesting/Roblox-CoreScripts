local CatalogNetworking = script:FindFirstAncestor("CatalogNetworking")
local parent = CatalogNetworking.Parent

local Signals = require(parent.Signals)
local Promise = require(parent.Promise)
local Dash = require(parent.Dash)

local fetchBundleOwnership = require(CatalogNetworking.networkRequests.fetchBundleOwnership)

local signal, fn = Signals.createSignal({})

local function fetchAndCache(p, items)
	local result = signal(false)
	local list = {}
	for _, item in items do
		if result[tostring(item)] == nil then
			table.insert(list, item)
		end
	end
	if #list == 0 then
		return Promise.resolve()
	end

	local mapped = Dash.map(list, function(item)
		return fetchBundleOwnership(p, item)
	end)

	return Promise.all(mapped):andThen(function(items)
		local clone = table.clone(signal(false))
		for _, item in items do
			if item then
				clone[item.id] = item.owned
			end
		end
		fn(clone)
	end)
end

local function isOwned(key: string)
	return signal(false)[key]
end

local function clear()
	fn({})
end

local function markOwned(items)
	local clone = table.clone(signal(false))
	for _, item in items do
		clone[item] = true
	end
	fn(clone)
end

return {
	getCache = signal,
	fetchAndCache = fetchAndCache,
	isOwned = isOwned,
	clear = clear,
	markOwned = markOwned,
}