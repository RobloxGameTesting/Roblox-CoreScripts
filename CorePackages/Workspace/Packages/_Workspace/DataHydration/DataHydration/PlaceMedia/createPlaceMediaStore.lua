local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local createSingleEntityResolver = require(DataHydration.createSingleEntityResolver)

local fetchPlaceMedia = require(script.Parent.fetchPlaceMedia)
local PlaceMediaStoreTypes = require(script.Parent.PlaceMediaStoreTypes)

local function createPlaceMediaStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl }

	local singleEntityResolver = createSingleEntityResolver(function(p: number)
		return fetchPlaceMedia.fetchMedia(p, v)
	end)

	return {
		getMedia = singleEntityResolver.get,
		fetchMedia = singleEntityResolver.fetch,
		getAndFetchMedia = singleEntityResolver.getAndFetch,
		updateMedia = singleEntityResolver.update,
		clear = singleEntityResolver.clear,
		dispose = singleEntityResolver.dispose,
	}
end

return createPlaceMediaStore