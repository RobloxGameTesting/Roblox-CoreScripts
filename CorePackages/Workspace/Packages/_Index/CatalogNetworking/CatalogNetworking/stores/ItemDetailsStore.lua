local CatalogNetworking = script:FindFirstAncestor("CatalogNetworking")
local parent = CatalogNetworking.Parent

local Signals = require(parent.Signals)
local Promise = require(parent.Promise)

local Types = require(CatalogNetworking.Types)
local fetchItemDetails = require(CatalogNetworking.networkRequests.fetchItemDetails)

local signal, fn = Signals.createSignal({})

local function fetchAndCache(p, items)
	local result = signal(false)
	local list = {}
	for _, item in items do
		if not result[tostring(item.id)] then
			table.insert(list, item)
		end
	end
	if #list == 0 then
		return Promise.resolve()
	end

	return fetchItemDetails(p, list):andThen(function(p)
		if p and p.data then
			local clone = table.clone(signal(false))
			for _, v in p.data do
				clone[tostring(v.id)] = v
			end
			fn(clone)
		end
	end)
end

local function getItem(key: string)
	return signal(false)[key]
end

local function clear()
	fn({})
end

return {
	getCache = signal,
	fetchAndCache = fetchAndCache,
	getItem = getItem,
	clear = clear,
}