local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local MomentsStoreTypes = require(script.Parent.MomentsStoreTypes)
local fetchMomentsByIds = require(script.Parent.Requests.fetchMomentsByIds)

local function createMomentsStore(options)
	local options2 = options or {}

	local function getMomentsByIds(p, p2: string?)
		return HttpClient.asPromise(fetchMomentsByIds(p, options2.network, p2))
	end

	return { getMomentsByIds = getMomentsByIds }
end

return createMomentsStore