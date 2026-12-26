local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local createSingleEntityResolver = require(DataHydration.createSingleEntityResolver)

local fetchUniverseActivation = require(script.Parent.fetchUniverseActivation)
local UniverseActivationStoreTypes = require(script.Parent.UniverseActivationStoreTypes)

local function createUniverseActivationStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl }

	local singleEntityResolver = createSingleEntityResolver(function(p: number)
		return fetchUniverseActivation.fetchEligibility(p, v)
	end)
	local singleEntityResolver2 = createSingleEntityResolver(function(p: number)
		return fetchUniverseActivation.fetchAudiences(p, v)
	end)

	local function refreshEligibility(p: number)
		return fetchUniverseActivation.fetchEligibility(p, v)
			:andThen(function(p2)
				singleEntityResolver.cache.replaceItem(tostring(p), p2)
				return p2
			end)
	end

	local function activate(p: number, p2)
		return fetchUniverseActivation.activate(p, p2, v):andThen(function(p3)
			singleEntityResolver.fetch(p)
			return p3
		end)
	end

	local function deactivate(p: number)
		return fetchUniverseActivation.deactivate(p, v):andThen(function(p2)
			singleEntityResolver.fetch(p)
			return p2
		end)
	end

	local function setAudiences(p: number, audiences)
		return fetchUniverseActivation.setAudiences(p, audiences, v)
			:andThen(function(p2)
				singleEntityResolver2.update(p, p2)
				return p2
			end)
	end

	local function clear()
		singleEntityResolver.clear()
		singleEntityResolver2.clear()
	end

	local function dispose()
		singleEntityResolver.dispose()
		singleEntityResolver2.dispose()
	end

	return {
		getEligibility = singleEntityResolver.get,
		fetchEligibility = singleEntityResolver.fetch,
		getAndFetchEligibility = singleEntityResolver.getAndFetch,
		refreshEligibility = refreshEligibility,
		updateEligibility = singleEntityResolver.update,

		activate = activate,
		deactivate = deactivate,
		setAudiences = setAudiences,
		getAudiences = singleEntityResolver2.get,
		fetchAudiences = singleEntityResolver2.fetch,
		getAndFetchAudiences = singleEntityResolver2.getAndFetch,

		clear = clear,
		dispose = dispose,
	}
end

return createUniverseActivationStore