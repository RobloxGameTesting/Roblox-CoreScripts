local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local MomentsStoreTypes = require(script.Parent.MomentsStoreTypes)
local fetchFollowingMoments = require(script.Parent.Requests.fetchFollowingMoments)

local function createMomentsFollowingStore(options)
	local options2 = options or {}

	local function getFollowing(p: string?)
		return HttpClient.asPromise(fetchFollowingMoments(p, options2.network))
	end

	return {
		getFollowing = getFollowing,
		clear = function() end,
		dispose = function() end,
	}
end

return createMomentsFollowingStore