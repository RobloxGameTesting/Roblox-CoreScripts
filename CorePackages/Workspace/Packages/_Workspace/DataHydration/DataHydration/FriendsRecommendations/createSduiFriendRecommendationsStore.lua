local DataHydration = script:FindFirstAncestor("DataHydration")

local createDataCache = require(DataHydration.createDataCache)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local SduiFriendRecommendationTypes = require(script.Parent.SduiFriendRecommendationTypes)
local SduiRecommendationType = require(script.Parent.SduiRecommendationType)

local function createFriendRecommendationsStore()
	local dataCache = createDataCache()
	local set = {}

	local function getFriendRecommendation(p: string)
		local item = dataCache.getItem(p)
		return {
			data = function(p)
				local data = item.data(p)
				return if data and data.recommendationType ~= SduiRecommendationType.Invalid then data else nil
			end,
			status = item.status,
		}
	end

	local function replaceFriendRecommendations(items)
		for k in set do
			if items[k] == nil then
				dataCache.replaceItem(k, { recommendationType = SduiRecommendationType.Invalid })
			end
		end

		dataCache.replaceItems(items)
		set = {}
		for k in items do
			set[k] = true
		end
	end

	local function dispose()
		set = {}
		dataCache.dispose()
	end

	return {
		getFriendRecommendation = getFriendRecommendation,
		replaceFriendRecommendations = replaceFriendRecommendations,
		dispose = dispose,
	}
end

return createFriendRecommendationsStore