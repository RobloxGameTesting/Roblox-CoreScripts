local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local createSingleEntityResolver = require(DataHydration.createSingleEntityResolver)

local fetchCreatorEligibility = require(script.Parent.fetchCreatorEligibility)
local CreatorEligibilityStoreTypes = require(script.Parent.CreatorEligibilityStoreTypes)

local function createCreatorEligibilityStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl }

	local singleEntityResolver = createSingleEntityResolver(function(p: number)
		return fetchCreatorEligibility.fetchEligibility(p, v)
	end)

	return {
		getEligibility = singleEntityResolver.get,
		fetchEligibility = singleEntityResolver.fetch,
		getAndFetchEligibility = singleEntityResolver.getAndFetch,
		updateEligibility = singleEntityResolver.update,
		clear = singleEntityResolver.clear,
		dispose = singleEntityResolver.dispose,
	}
end

return createCreatorEligibilityStore