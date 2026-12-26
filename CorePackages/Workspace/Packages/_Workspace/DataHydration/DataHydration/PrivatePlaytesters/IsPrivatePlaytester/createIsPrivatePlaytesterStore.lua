local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local createSingleEntityResolver = require(DataHydration.createSingleEntityResolver)

local fetchIsPrivatePlaytester = require(script.Parent.fetchIsPrivatePlaytester)
local IsPrivatePlaytesterStoreTypes = require(script.Parent.IsPrivatePlaytesterStoreTypes)

local function createIsPrivatePlaytesterStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl }

	local singleEntityResolver = createSingleEntityResolver(function(p: number)
		return fetchIsPrivatePlaytester(p, v)
	end)

	return {
		get = singleEntityResolver.get,
		fetch = singleEntityResolver.fetch,
		getAndFetch = singleEntityResolver.getAndFetch,
		update = singleEntityResolver.update,

		clear = singleEntityResolver.clear,
		dispose = singleEntityResolver.dispose,
	}
end

return createIsPrivatePlaytesterStore