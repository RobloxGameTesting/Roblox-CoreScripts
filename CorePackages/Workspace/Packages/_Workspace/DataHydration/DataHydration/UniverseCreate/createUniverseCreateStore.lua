local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local fetchUniverseCreate = require(script.Parent.fetchUniverseCreate)
local UniverseCreateStoreTypes = require(script.Parent.UniverseCreateStoreTypes)
local UniverseSearch = require(DataHydration.UniverseSearch)

local function createUniverseCreateStore(options)
	local options2 = options or {}
	local getSearchStore = options2.getSearchStore or function()
		return UniverseSearch.getUniverseSearchStore()
	end

	local function createUniverse(p)
		return fetchUniverseCreate(p, { network = options2.network, baseUrl = options2.baseUrl }):andThen(
			function(p)
				getSearchStore().invalidateAll()
				return p
			end
		)
	end

	return { createUniverse = createUniverse }
end

return createUniverseCreateStore