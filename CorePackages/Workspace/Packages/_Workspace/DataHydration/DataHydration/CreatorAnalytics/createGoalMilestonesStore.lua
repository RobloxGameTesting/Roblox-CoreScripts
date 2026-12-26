local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local fetchGoalMilestones = require(script.Parent.fetchGoalMilestones)
local GoalMilestonesTypes = require(script.Parent.GoalMilestonesTypes)

local function createGoalMilestonesStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl }

	local dataResolver = createDataResolver({
		cache = createDataCache(options2.ttlSeconds),
		supportsMultiGet = false,
		replaceItems = true,

		fetchFn = function(p: string, _)
			return fetchGoalMilestones(tonumber(p), v)
		end,
	})

	local function getAndFetchGoalMilestones(p: number)
		local fetchItem = dataResolver.getAndFetchItem(tostring(p))
		return fetchItem
	end

	return {
		getAndFetchGoalMilestones = getAndFetchGoalMilestones,
		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createGoalMilestonesStore