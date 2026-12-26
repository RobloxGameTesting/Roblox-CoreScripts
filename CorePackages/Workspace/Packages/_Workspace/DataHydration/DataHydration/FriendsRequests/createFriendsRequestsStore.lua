local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local DataStatus = DataHydrationTypes.DataStatus
local getLocalPlayerUserId = require(DataHydration.DataHydrationUtils).getLocalPlayerUserId
local mergeListsWithoutDuplicates = require(DataHydration.DataHydrationUtils).mergeListsWithoutDuplicates

local Signals = require(parent.Signals)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local FFlagShowRequestsInCarouselForAllUsers = require(parent.SharedFlags).FFlagShowRequestsInCarouselForAllUsers
local FFlagFriendsStoresRealtimeListener = require(parent.SharedFlags).FFlagFriendsStoresRealtimeListener

local FFlagAddFriendsPageUpdateOnNewFriendshipRequest = require(parent.SharedFlags).FFlagAddFriendsPageUpdateOnNewFriendshipRequest
local FFlagAddFriendsPageKeepAcceptedRequest = require(parent.SharedFlags).FFlagAddFriendsPageKeepAcceptedRequest

local Requests = require(script.Parent.Requests)
local FriendsRequestsStoreTypes = require(script.Parent.FriendsRequestsStoreTypes)
local FriendsStore = require(DataHydration.Friends.FriendsStore)
local FriendshipNotifications = require(DataHydration.Friends.FriendshipNotifications)
local EventType = FriendshipNotifications.EventType

local defineFastInt = game:DefineFastInt("FriendsRequestsPageSize", 25)

local defineFastInt2 = game:DefineFastInt("FriendsRequestsCacheTtlSec", 0)

local function getCacheTTL(defineFastInt: number): number -- 1 equivalent call inferred from this helper
	return if defineFastInt > 0 then defineFastInt else math.huge
end

local function normalizeId(id): string? -- 2 equivalent calls inferred from this helper
	if id == nil then
		return nil
	end
	return tostring(id)
end

local function normalizeCursor(nextPageCursor: string?): string? -- 1 equivalent call inferred from this helper
	if nextPageCursor == nil or nextPageCursor == "" then
		return nil
	end
	return nextPageCursor
end

local function normalizeFriendRequest(data)
	local id = normalizeId(data.id) -- inferred equivalent call
	if not id then
		return nil
	end

	local friendRequest = data.friendRequest

	local mutualFriendsIds
	if data.mutualFriendsList then
		local texts = {}
		for _, mutualFriend in data.mutualFriendsList do
			table.insert(texts, tostring(mutualFriend))
		end
		mutualFriendsIds = texts
	end

	return {
		id = id,
		isUnseen = data.isUnseen,
		sentAt = if friendRequest and friendRequest.sentAt then DateTime.fromIsoDate(friendRequest.sentAt) else nil,
		sourceUniverseId = if friendRequest then friendRequest.sourceUniverseId else nil,
		originSourceType = if friendRequest then friendRequest.originSourceType else nil,
		contactName = if friendRequest then friendRequest.contactName else nil,
		mutualFriendsIds = mutualFriendsIds,
	}
end

local function normalizeGetFriendRequestsResponse(p)
	local requests = {}
	local data = if p and p.data then p.data else {}

	for _, data2 in data do
		local friendRequest = normalizeFriendRequest(data2)
		if friendRequest then
			table.insert(requests, friendRequest)
		end
	end

	local cursor = normalizeCursor(if p then p.nextPageCursor else nil) -- inferred equivalent call
	return {
		requests = requests,
		nextPageCursor = cursor,
		hasMore = cursor ~= nil,
	}
end

local function updateFriendshipStatusesForPage(getFriendRequestsResponse)
	local friendsStore = FriendsStore.get()
	for _, request in getFriendRequestsResponse.requests do
		friendsStore.UpdateFriendshipStatus(request.id, Enum.FriendStatus.FriendRequestReceived)
	end
end

local function mergeFriendsRequestsPage(data, getFriendRequestsResponse, nextPageCursor)
	if data then
		if data.nextPageCursor ~= nextPageCursor then
			return data
		end

		return {
			requests = mergeListsWithoutDuplicates(data.requests, getFriendRequestsResponse.requests, "id"),
			nextPageCursor = getFriendRequestsResponse.nextPageCursor,
			hasMore = getFriendRequestsResponse.hasMore,
		}
	end

	return {
		requests = getFriendRequestsResponse.requests,
		nextPageCursor = getFriendRequestsResponse.nextPageCursor,
		hasMore = getFriendRequestsResponse.hasMore,
	}
end

local function resolveLocalUserId(p) -- 13 equivalent calls inferred from this helper
	local currentUserId = LocalUserIdStore.getCurrentUserId(p)
	if currentUserId ~= "" then
		return currentUserId
	end
	local localPlayerUserId = getLocalPlayerUserId()
	return if localPlayerUserId then tostring(localPlayerUserId) else ""
end

local function createFriendsRequestsStore()
	local dataCache = createDataCache(getCacheTTL(defineFastInt2)) -- inferred equivalent call
	local dataCache2 = createDataCache()
	local dataCache3 = createDataCache()

	local flag = false
	local v

	local function stageSessionId(kind: string?) -- 3 equivalent calls inferred from this helper
		v = if kind ~= "" then kind else nil
	end

	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		replaceItems = true,
		fetchFn = function(_, p)
			local data = if flag then nil else p.data(false)
			flag = false

			local nextPageCursor = if data then data.nextPageCursor else nil

			return Requests.GetFriendsRequests(nextPageCursor, defineFastInt, v)
				:andThen(function(p2)
					local getFriendRequestsResponse = normalizeGetFriendRequestsResponse(p2)

					updateFriendshipStatusesForPage(getFriendRequestsResponse)

					local data2 = data
					if FFlagFriendsStoresRealtimeListener and data then
						data2 = p.data(false) or data
					end
					return mergeFriendsRequestsPage(data2, getFriendRequestsResponse, nextPageCursor)
				end)
				:catch(function(message)
					error(message)
				end)
		end,
	})

	local dataResolver2 = createDataResolver({
		cache = dataCache2,
		supportsMultiGet = false,
		replaceItems = true,
		fetchFn = function(_)
			return Requests.GetFriendRequestsCount():andThen(function(p)
				return if p and p.count then p.count else 0
			end)
		end,
	})

	local dataResolver3 = createDataResolver({
		cache = dataCache3,
		supportsMultiGet = false,
		replaceItems = true,
		fetchFn = function(_)
			return Requests.GetNewFriendRequestsCount():andThen(function(p)
				return if p and p.count then p.count else 0
			end)
		end,
	})

	local function fetchMoreFriendsRequests(p: string?)
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		local cachedItem = dataResolver.getCachedItem(localUserId)
		local data = cachedItem.data(false)

		if data == nil or not data.hasMore or data.nextPageCursor == nil then
			return
		end

		if cachedItem.status(false) == DataStatus.NotReady then
			return
		end

		if dataResolver.isRequestInQueueOrInFlight(localUserId) then
			return
		end
		stageSessionId(p) -- inferred equivalent call

		dataResolver.fetchItem(localUserId)
	end

	local function refetchFriendRequests(sessionId: string?) -- 2 equivalent calls inferred from this helper
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		if dataResolver.isRequestInQueueOrInFlight(localUserId) then
			return
		end
		stageSessionId(sessionId) -- inferred equivalent call

		flag = true
		dataResolver.fetchItem(localUserId)
	end

	local function declineAllFriendRequests()
		return Requests.DeclineAllFriendRequests():andThen(function(p)
			local localUserId = resolveLocalUserId(false) -- inferred equivalent call
			dataCache.replaceItem(localUserId, {
				requests = {},
				nextPageCursor = nil,
				hasMore = false,
			})
			dataCache2.replaceItem(localUserId, 0)

			return p
		end)
	end

	local function getFriendsRequests(data)
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		if data and data.skipFetch then
			return dataResolver.getCachedItem(localUserId)
		end

		if data and data.forceFetch then
			refetchFriendRequests(if data then data.sessionId else nil) -- inferred equivalent call
		end

		stageSessionId(if data then data.sessionId else nil) -- inferred equivalent call
		return dataResolver.getAndFetchItem(localUserId)
	end

	local function refetchFriendRequestCount() -- 1 equivalent call inferred from this helper
		dataResolver2.fetchItem(resolveLocalUserId(false)) -- inferred equivalent call
	end

	local function getFriendsRequestCount(p)
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		if p and p.skipFetch then
			return dataResolver2.getCachedItem(localUserId)
		end

		if p and p.forceFetch then
			refetchFriendRequestCount() -- inferred equivalent call
		end

		return dataResolver2.getAndFetchItem(localUserId)
	end

	local function getNewFriendsRequestCount(p)
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		if p and p.skipFetch then
			return dataResolver3.getCachedItem(localUserId)
		end

		return dataResolver3.getAndFetchItem(localUserId)
	end

	local function refetchNewFriendRequestCount()
		dataResolver3.fetchItem(resolveLocalUserId(false)) -- inferred equivalent call
	end

	local function clearNewFriendRequestCount() -- 1 equivalent call inferred from this helper
		dataCache3.replaceItem(resolveLocalUserId(false), 0) -- inferred equivalent call
	end

	local function clearNewFriendRequest()
		return Requests.ClearNewFriendRequests():andThen(function()
			clearNewFriendRequestCount() -- inferred equivalent call
		end)
	end

	local function removeFriendRequestByUserId(otherUserId)
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		local data = dataResolver.getCachedItem(localUserId).data(false)
		if data == nil then
			return
		end
		local requests = {}
		local flag = false
		for _, request in data.requests do
			if request.id ~= otherUserId then
				table.insert(requests, request)
			else
				flag = true
			end
		end
		if not flag then
			return
		end
		dataCache.replaceItem(localUserId, {
			requests = requests,
			nextPageCursor = data.nextPageCursor,
			hasMore = data.hasMore,
		})
	end

	local function appendNewUserId(otherUserId)
		local id = normalizeId(otherUserId) -- inferred equivalent call
		if not id then
			return
		end
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		local data = dataResolver.getCachedItem(localUserId).data(false)

		local v = {
			id = id,
			isUnseen = true,
		}

		if data == nil then
			if FFlagShowRequestsInCarouselForAllUsers then
				refetchFriendRequests("") -- inferred equivalent call
			else
				dataCache.replaceItem(localUserId, {
					requests = { v },
					nextPageCursor = nil,
					hasMore = false,
				})
			end
		else
			local requests = { v }

			for _, request in data.requests do
				if request.id ~= id then
					table.insert(requests, request)
				end
			end

			dataCache.replaceItem(localUserId, {
				requests = requests,
				nextPageCursor = data.nextPageCursor,
				hasMore = data.hasMore,
			})
		end

		FriendsStore.get().UpdateFriendshipStatus(id, Enum.FriendStatus.FriendRequestReceived)
	end

	local function handleFriendshipNotification(data)
		local eventType = data.eventType
		local flag = eventType == EventType.Requested and not data.isLocalUserSender

		local v = flag or eventType == EventType.Declined or eventType == EventType.Created
		if not v then
			return
		end
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		if flag then
			local flag2 = dataResolver.getCachedItem(localUserId).data(false) ~= nil
			if FFlagAddFriendsPageUpdateOnNewFriendshipRequest and flag2 then
				appendNewUserId(data.otherUserId)
			end
		elseif eventType == EventType.Declined or not FFlagAddFriendsPageKeepAcceptedRequest then
			removeFriendRequestByUserId(data.otherUserId)
		end

		if
			dataResolver2.isRequestInQueueOrInFlight(localUserId)
			or dataResolver2.getCachedItem(localUserId).data(false) ~= nil
		then
			dataResolver2.refetchItem(localUserId)
		end
	end

	local fn
	if FFlagFriendsStoresRealtimeListener then
		fn = FriendshipNotifications.observe(function()
			return resolveLocalUserId(false) -- inferred equivalent call
		end, handleFriendshipNotification)
	end

	local function clear()
		dataResolver.clear()
		dataResolver2.clear()
		dataResolver3.clear()
	end

	local function dispose()
		dataResolver.dispose()
		dataResolver2.dispose()
		dataResolver3.dispose()
		if fn then
			fn()
		end
	end

	return {
		getFriendsRequests = getFriendsRequests,
		fetchMoreFriendsRequests = fetchMoreFriendsRequests,
		refetchFriendRequests = refetchFriendRequests,
		declineAllFriendRequests = declineAllFriendRequests,
		removeFriendRequestByUserId = removeFriendRequestByUserId,
		appendNewUserId = appendNewUserId,
		getFriendsRequestCount = getFriendsRequestCount,
		refetchFriendRequestCount = refetchFriendRequestCount,
		getNewFriendsRequestCount = getNewFriendsRequestCount,
		refetchNewFriendRequestCount = refetchNewFriendRequestCount,
		clearNewFriendRequest = clearNewFriendRequest,
		clearNewFriendRequestCount = clearNewFriendRequestCount,
		clear = clear,
		dispose = dispose,
	}
end

return createFriendsRequestsStore