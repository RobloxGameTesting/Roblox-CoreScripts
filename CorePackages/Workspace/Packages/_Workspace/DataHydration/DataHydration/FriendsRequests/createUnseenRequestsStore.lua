local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local getLocalPlayerUserId = require(DataHydration.DataHydrationUtils).getLocalPlayerUserId

local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local Signals = require(parent.Signals)

local Requests = require(script.Parent.Requests)
local FriendsRequestsStoreTypes = require(script.Parent.FriendsRequestsStoreTypes)

local function resolveLocalUserId(p) -- 3 equivalent calls inferred from this helper
	local currentUserId = LocalUserIdStore.getCurrentUserId(p)
	if currentUserId ~= "" then
		return currentUserId
	end
	local localPlayerUserId = getLocalPlayerUserId()
	return if localPlayerUserId then tostring(localPlayerUserId) else ""
end

local function createUnseenRequestsStore()
	local dataCache = createDataCache()

	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		replaceItems = true,
		fetchFn = function(_: string)
			return Requests.GetNewFriendRequestsCount():andThen(function(p)
				return if p and p.count then p.count else 0
			end)
		end,
	})

	local function clearUnseenRequestCount() -- 1 equivalent call inferred from this helper
		dataCache.replaceItem(resolveLocalUserId(false), 0) -- inferred equivalent call
	end

	local function clearUnseenRequest()
		return Requests.ClearNewFriendRequests():andThen(function()
			clearUnseenRequestCount() -- inferred equivalent call
		end)
	end

	local function refetchUnseenRequestCount()
		dataResolver.fetchItem(resolveLocalUserId(false)) -- inferred equivalent call
	end

	local function getUnseenRequestCount(p)
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		if p and p.skipFetch then
			return dataResolver.getCachedItem(localUserId)
		end

		return dataResolver.getAndFetchItem(localUserId)
	end

	local function clear()
		dataResolver.clear()
	end

	local function dispose()
		dataResolver.dispose()
	end

	return {
		getUnseenRequestCount = getUnseenRequestCount,
		refetchUnseenRequestCount = refetchUnseenRequestCount,
		clearUnseenRequest = clearUnseenRequest,
		clearUnseenRequestCount = clearUnseenRequestCount,
		clear = clear,
		dispose = dispose,
	}
end

return createUnseenRequestsStore