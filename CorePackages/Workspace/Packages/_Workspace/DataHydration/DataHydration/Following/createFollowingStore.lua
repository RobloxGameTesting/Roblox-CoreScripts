local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local Cryo = require(parent.Cryo)
local Promise = require(parent.Promise)

local Requests = require(script.Parent.Requests)
local FollowingStoreTypes = require(script.Parent.FollowingStoreTypes)
local classifyFollowingError = require(script.Parent.classifyFollowingError)

game:DefineFastInt("FollowingStoreProcessDelaySec", 1)
local function getFIntFollowingStoreProcessDelaySec() -- 2 equivalent calls inferred from this helper
	return game:GetFastInt("FollowingStoreProcessDelaySec")
end

local function normalizeId(userId): string? -- 1 equivalent call inferred from this helper
	if userId == nil then
		return nil
	end
	return tostring(userId)
end

local function createFollowingStore()
	local dataCache = createDataCache()
	local dataCache2 = createDataCache()

	local function fetchFollowingExists(items) -- 2 equivalent calls inferred from this helper
		return Requests.GetFollowingExists(items):andThen(function(p)
			local followings = if p and p.followings then p.followings else {}

			local isFollowing = {}
			local isFollowed = {}
			for _, following in followings do
				local id = normalizeId(following.userId) -- inferred equivalent call
				if id then
					isFollowing[id] = following.isFollowing == true
					isFollowed[id] = following.isFollowed == true
				end
			end

			for _, item in items do
				if isFollowing[item] == nil then
					isFollowing[item] = false
				end
				if isFollowed[item] == nil then
					isFollowed[item] = false
				end
			end

			return {
				isFollowing = isFollowing,
				isFollowed = isFollowed,
			}
		end)
	end

	local dataResolver = createDataResolver({
		cache = dataCache,
		queueProcessDelaySec = getFIntFollowingStoreProcessDelaySec(), -- inferred equivalent call
		requestBatchSize = 100,
		fetchFn = function(p)
			return fetchFollowingExists(Cryo.Dictionary.keys(p)):andThen( -- inferred equivalent call
				function(p)
					dataCache2.replaceItems(p.isFollowed)
					return p.isFollowing
				end
			)
		end,
		supportsMutations = true,
	})

	local dataResolver2 = createDataResolver({
		cache = dataCache2,
		queueProcessDelaySec = getFIntFollowingStoreProcessDelaySec(), -- inferred equivalent call
		requestBatchSize = 100,
		fetchFn = function(p)
			return fetchFollowingExists(Cryo.Dictionary.keys(p)):andThen( -- inferred equivalent call
				function(p)
					dataCache.replaceItems(p.isFollowing)
					return p.isFollowed
				end
			)
		end,
		supportsMutations = true,
	})

	local getOptimisticCachedItem = dataResolver.getOptimisticCachedItem
	local getOptimisticAndFetchItem = dataResolver.getOptimisticAndFetchItem
	local getOptimisticCachedItem2 = dataResolver2.getOptimisticCachedItem
	local getOptimisticAndFetchItem2 = dataResolver2.getOptimisticAndFetchItem

	local function GetIsFollowing(p, p2)
		if p2 and p2.skipFetch then
			return getOptimisticCachedItem(p)
		end
		if dataResolver2.isRequestInQueueOrInFlight(p) then
			return getOptimisticCachedItem(p)
		end
		return getOptimisticAndFetchItem(p)
	end

	local function GetIsFollowed(p, p2)
		if p2 and p2.skipFetch then
			return getOptimisticCachedItem2(p)
		end
		if dataResolver.isRequestInQueueOrInFlight(p) then
			return getOptimisticCachedItem2(p)
		end
		return getOptimisticAndFetchItem2(p)
	end

	local function writeFollowing(p, isFollowing: boolean, user, p2)
		dataResolver.setMutation(p, isFollowing)

		return user(p, p2):andThen(function()
			dataResolver.commitMutation(p)
			return { type = "success", isFollowing = isFollowing }
		end, function(err)
			dataResolver.clearMutation(p)
			return Promise.reject(classifyFollowingError(err))
		end)
	end

	local function Follow(a, b)
		return writeFollowing(a, true, Requests.FollowUser, b)
	end

	local function Unfollow(a, b)
		return writeFollowing(a, false, Requests.UnfollowUser, b)
	end

	local function clear()
		dataResolver.clear()
		dataResolver2.clear()
	end

	local function dispose()
		dataResolver.dispose()
		dataResolver2.dispose()
	end

	return {
		GetIsFollowing = GetIsFollowing,
		GetIsFollowed = GetIsFollowed,
		Follow = Follow,
		Unfollow = Unfollow,
		clear = clear,
		dispose = dispose,
	}
end

return createFollowingStore