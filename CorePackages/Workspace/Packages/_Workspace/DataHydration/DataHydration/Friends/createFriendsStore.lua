local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local DataStatus = DataHydrationTypes.DataStatus
local getLocalPlayerUserId = require(DataHydration.DataHydrationUtils).getLocalPlayerUserId
local mergeListsWithoutDuplicates2 = require(DataHydration.DataHydrationUtils).mergeListsWithoutDuplicates

local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)
local SharedFlags = require(parent.SharedFlags)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local FFlagFriendsStoreSortOnlineFriendsByRank = SharedFlags.FFlagFriendsStoreSortOnlineFriendsByRank
local FFlagPresenceRefetchTelemetryEnabled = require(DataHydration.Flags.FFlagPresenceRefetchTelemetryEnabled)

local FFlagAddFriendsPageTrustedFriendRequestSection = require(parent.SharedFlags).FFlagAddFriendsPageTrustedFriendRequestSection
local FFlagPresenceLocationType = SharedFlags.FFlagPresenceLocationType
local FFlagFriendsStoresRealtimeListener = SharedFlags.FFlagFriendsStoresRealtimeListener
local Requests = require(DataHydration.Friends.Requests)
local FriendshipNotifications = require(DataHydration.Friends.FriendshipNotifications)
local EventType = FriendshipNotifications.EventType
local FindFriendsSort = require(DataHydration.Friends.Enums.FindFriendsSort)
local mapFriendshipStatusToEnum = require(DataHydration.Friends.mapFriendshipStatusToEnum)

local PresenceStore = require(DataHydration.Presence.PresenceStore)
local normalizePresenceRawData = require(DataHydration.Presence.normalizePresenceRawData)
local PresenceType = require(DataHydration.Presence.Enums.PresenceType)
local createPresenceStore = require(DataHydration.Presence.createPresenceStore)

game:DefineFastInt("FriendsStoreProcessDelaySec", 1)
local function getFIntFriendsStoreProcessDelaySec() -- 2 equivalent calls inferred from this helper
	return game:GetFastInt("FriendsStoreProcessDelaySec")
end

local defineFastInt = game:DefineFastInt("OnlineFriendsCacheTtlSec", 0)
local defineFastInt2 = game:DefineFastInt("IsFriendsWithCacheTtlSec", 0)
local defineFastInt3 = game:DefineFastInt("AllFriendsCacheTtlSec", 0)
local defineFastInt4 = game:DefineFastInt("FriendshipStatusCacheTtlSec", 0)
local defineFastInt5 = game:DefineFastInt("FriendsCountCacheTtlSec", 0)

local function getCacheTTL(defineFastInt) -- 5 equivalent calls inferred from this helper
	return if defineFastInt and defineFastInt > 0 then defineFastInt else math.huge
end

local defineFastInt6 = game:DefineFastInt("FriendsPageSize", 50)
local defineFastInt7 = game:DefineFastInt("InitialFriendsPageSize", 20)

local function normalizeId(id): string? -- 5 equivalent calls inferred from this helper
	if not id then
		return nil
	end

	return tostring(id)
end

local function normalizeStoredOnlineFriendRow(p)
	if not p or type(p) ~= "table" or p.id == nil then
		return nil
	end
	return {
		id = tostring(p.id),
		sortScore = tonumber(p.sortScore) or 0,
	}
end

local function normalizePresenceFromOnlineFriendsRow(p)
	if not p or type(p) ~= "table" or p.id == nil then
		return nil
	end

	local userPresence = p.userPresence
	if not userPresence or type(userPresence) ~= "table" then
		return nil
	end

	local v = {
		userPresenceType = userPresence.UserPresenceType,
		lastLocation = userPresence.lastLocation,
		lastOnline = userPresence.lastOnline,
		gameId = userPresence.gameInstanceId,
		placeId = userPresence.placeId,
		rootPlaceId = userPresence.rootPlaceId,
		universeId = userPresence.universeId,
		locationType = if FFlagPresenceLocationType then userPresence.UserLocationType else nil,
	}
	return normalizePresenceRawData(v, p.id)
end

local function normalizeFindFriendsNextCursor(nextCursor: string?): string? -- 3 equivalent calls inferred from this helper
	if nextCursor == nil or nextCursor == "" then
		return nil
	end
	return nextCursor
end

local function normalizeFindFriendsPageResponse(data)
	local friends = {}
	local pageItems = if data and data.PageItems then data.PageItems else {}

	for _, pageItem in pageItems do
		local id = normalizeId(pageItem.id) -- inferred equivalent call
		if id then
			table.insert(friends, { id = id })
		end
	end

	local findFriendsNextCursor = normalizeFindFriendsNextCursor(if data then data.NextCursor else nil) -- inferred equivalent call
	local hasMore = if data and data.HasMore ~= nil then data.HasMore else findFriendsNextCursor ~= nil

	return {
		friends = friends,
		nextCursor = findFriendsNextCursor,
		hasMore = hasMore,
	}
end

local function mergeListsWithoutDuplicates(friends, list, key: string?)
	if not list or #list == 0 then
		return friends or {}
	end
	if not friends or #friends == 0 then
		return list
	end

	local set = Cryo.List.toSet(Cryo.List.map(friends, function(option)
		return if key then option[key] else option
	end))

	local filtered = Cryo.List.filter(list, function(item): boolean
		local key2 = if key then item[key] else item
		return not set[key2]
	end)

	return Cryo.List.join(table.clone(friends), filtered)
end

local function mergeAllFriendsPage(data, findFriendsPageResponse, nextCursor: string?)
	if data then
		if normalizeFindFriendsNextCursor(data.nextCursor) ~= normalizeFindFriendsNextCursor(nextCursor) then -- inferred equivalent call
			return data
		end

		local friends
		if FFlagAddFriendsPageTrustedFriendRequestSection then
			friends = mergeListsWithoutDuplicates2(data.friends, findFriendsPageResponse.friends, "id")
		else
			friends = mergeListsWithoutDuplicates(data.friends, findFriendsPageResponse.friends, "id")
		end

		return {
			friends = friends,
			nextCursor = findFriendsPageResponse.nextCursor,
			hasMore = findFriendsPageResponse.hasMore,
		}
	end

	return {
		friends = findFriendsPageResponse.friends,
		nextCursor = findFriendsPageResponse.nextCursor,
		hasMore = findFriendsPageResponse.hasMore,
	}
end

local function resolveLocalUserId(p) -- 17 equivalent calls inferred from this helper
	local currentUserId = LocalUserIdStore.getCurrentUserId(p)
	if currentUserId ~= "" then
		return currentUserId
	end
	local localPlayerUserId = getLocalPlayerUserId()
	return if localPlayerUserId then tostring(localPlayerUserId) else ""
end

local function createFriendsStore()
	local presenceStore = PresenceStore.get()

	local dataCache = createDataCache(getCacheTTL(defineFastInt)) -- inferred equivalent call
	local dataCache2 = createDataCache(getCacheTTL(defineFastInt2)) -- inferred equivalent call
	local dataCache3 = createDataCache(getCacheTTL(defineFastInt3)) -- inferred equivalent call
	local flag = false

	local dataCache4 = createDataCache(getCacheTTL(defineFastInt4)) -- inferred equivalent call
	local dataCache5 = createDataCache(getCacheTTL(defineFastInt5)) -- inferred equivalent call

	local byUniverseId = {}

	local function appendUserToAllFriends(id: string)
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		local data = dataCache3.getItem(localUserId).data(false)
		if data then
			local friends
			if FFlagAddFriendsPageTrustedFriendRequestSection then
				friends = mergeListsWithoutDuplicates2(data.friends, { { id = id } }, "id")
			else
				friends = mergeListsWithoutDuplicates(data.friends, { { id = id } }, "id")
			end
			if #friends == #data.friends then
				return
			end
			dataCache3.replaceItem(localUserId, {
				friends = friends,
				nextCursor = data.nextCursor,
				hasMore = data.hasMore,
			})
		end
	end

	local function UpdateIsFriendsWith(id: string, isFriend: boolean) -- 2 equivalent calls inferred from this helper
		dataCache2.replaceItem(id, isFriend)

		if isFriend then
			appendUserToAllFriends(id)
			dataCache4.replaceItem(id, Enum.FriendStatus.Friend)
		end

		if not isFriend then
			presenceStore.UpdateUserPresence(id, nil, { isUpdatedRealtime = false })
		end
	end

	local function updateOnlineFriendDependecies(id, p) -- 2 equivalent calls inferred from this helper
		presenceStore.UpdateUserPresence(id, p, { isUpdatedRealtime = true })
		UpdateIsFriendsWith(id, true) -- inferred equivalent call
	end

	local function updateOfflineFriendDependencies(id)
		local data = presenceStore.GetPresenceByUserId(id, { skipFetch = true }).data(false)
		presenceStore.UpdateUserPresence(
			id,
			data or normalizePresenceRawData({ userPresenceType = PresenceType.Offline }),
			{ isUpdatedRealtime = true }
		)
		UpdateIsFriendsWith(id, true) -- inferred equivalent call
	end

	local function applyGetOnlineFriendsResponseBody(p)
		local data = p and p.data or {}
		local storedOnlineFriendRowsById = {}

		for _, v in data do
			local id = normalizeId(v.id) -- inferred equivalent call
			local storedOnlineFriendRow = normalizeStoredOnlineFriendRow(v)
			local presenceFromOnlineFriendsRow = normalizePresenceFromOnlineFriendsRow(v)

			if id then
				storedOnlineFriendRowsById[id] = storedOnlineFriendRow
				updateOnlineFriendDependecies(id, presenceFromOnlineFriendsRow) -- inferred equivalent call
			end
		end

		return storedOnlineFriendRowsById
	end

	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		replaceItems = true,
		fetchFn = function(p: string, p2)
			local data = p2.data(false) or {}

			return Requests.GetOnlineFriends(p)
				:andThen(function(p)
					for _, v in data do
						local id = normalizeId(v and v.id) -- inferred equivalent call
						if id then
							presenceStore.UpdateUserPresence(
								id,
								normalizePresenceRawData({ userPresenceType = PresenceType.Offline }),
								{ isUpdatedRealtime = true }
							)
						end
					end

					return applyGetOnlineFriendsResponseBody(p)
				end)
				:catch(function(message)
					error(message)
				end)
		end,
	})

	local function fetchFriendshipStatuses(keys) -- 2 equivalent calls inferred from this helper
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		return Requests.MultiGetFriendshipStatuses(localUserId, keys)
			:andThen(function(p)
				local data = p and p.data or {}
				local mappedFriendshipStatuses = {}
				for _, v in data do
					local id = normalizeId(v.id) -- inferred equivalent call
					if id then
						mappedFriendshipStatuses[id] = mapFriendshipStatusToEnum(v.status)
					end
				end
				return mappedFriendshipStatuses
			end)
	end

	local dataResolver2 = createDataResolver({
		cache = dataCache2,
		queueProcessDelaySec = getFIntFriendsStoreProcessDelaySec(), -- inferred equivalent call
		fetchFn = function(p)
			return fetchFriendshipStatuses(Cryo.Dictionary.keys(p)):andThen( -- inferred equivalent call
				function(items)
					dataCache4.replaceItems(items)
					local result = {}
					for k, friendStatus in items do
						result[k] = friendStatus == Enum.FriendStatus.Friend
					end
					return result
				end
			)
		end,
	})

	local dataResolver3 = createDataResolver({
		cache = dataCache4,
		queueProcessDelaySec = getFIntFriendsStoreProcessDelaySec(), -- inferred equivalent call
		fetchFn = function(p)
			return fetchFriendshipStatuses(Cryo.Dictionary.keys(p)):andThen( -- inferred equivalent call
				function(items)
					local dict = {}
					for k, friendStatus in items do
						dict[k] = friendStatus == Enum.FriendStatus.Friend
					end
					dataCache2.replaceItems(dict)
					return items
				end
			)
		end,
	})

	local dataResolver4 = createDataResolver({
		cache = dataCache3,
		supportsMultiGet = false,
		replaceItems = true,
		fetchFn = function(p, p2)
			local data = if flag then nil else p2.data(false)
			flag = false

			local nextCursor = if data then data.nextCursor else nil
			local limit = if data then defineFastInt6 else defineFastInt7
			return Requests.GetFindFriendsPage(p, {
				limit = limit,
				cursor = nextCursor,
				sort = FindFriendsSort.FriendshipScore,
			}):andThen(function(data2)
				local findFriendsPageResponse = normalizeFindFriendsPageResponse(data2)
				for _, friend in findFriendsPageResponse.friends do
					updateOfflineFriendDependencies(friend.id)
				end

				return mergeAllFriendsPage(data, findFriendsPageResponse, nextCursor)
			end)
				:catch(function(message)
					error(message)
				end)
		end,
	})

	local dataResolver5 = createDataResolver({
		cache = dataCache5,
		supportsMultiGet = false,
		replaceItems = true,
		fetchFn = function(p: string)
			return Requests.GetFriendsCountFromUserId(p)
				:andThen(function(p)
					return if p then p.count else 0
				end)
		end,
	})

	local computed = Signals.createComputed(function(p)
		local localUserId = resolveLocalUserId(p) -- inferred equivalent call
		local fetchItem = dataResolver.getAndFetchItem(localUserId)
		local data = fetchItem.data(p)

		if data == nil then
			return nil
		end

		local result = {}
		for _, v in pairs(data) do
			if v then
				local presence = presenceStore.GetPresenceByUserId(v.id, { skipFetch = true }).data(p)
				local data2 = dataResolver2.getCachedItem(v.id).data(p)

				if
					data2
					and presence
					and presence.userPresenceType
					and presence.userPresenceType ~= PresenceType.Offline
				then
					table.insert(result, {
						id = v.id,
						sortScore = v.sortScore,
						presence = presence,
					})
				end
			end
		end

		if FFlagFriendsStoreSortOnlineFriendsByRank then
			table.sort(result, function(a, b)
				return a.sortScore > b.sortScore
			end)
		end

		return result
	end)

	local function GetOnlineFriends()
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		dataResolver.getAndFetchItem(localUserId)

		return computed
	end

	local computed2 = Signals.createComputed(function(p)
		local localUserId = resolveLocalUserId(p) -- inferred equivalent call
		return dataResolver.getCachedItem(localUserId).status(p)
	end)

	local function GetOnlineFriendsStatus()
		return computed2
	end

	local function GetOnlineFriendsByUniverseId(universeId: string)
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		dataResolver.getAndFetchItem(localUserId)

		local entry = byUniverseId[universeId]
		if entry then
			return entry
		end

		local computed3 = Signals.createComputed(function(p)
			local result = computed(p)
			if not result then
				return {}
			end

			local result2 = {}
			for _, v in result do
				if v.presence and v.presence.universeId == universeId then
					table.insert(result2, v)
				end
			end
			return result2
		end)

		byUniverseId[universeId] = computed3
		return computed3
	end

	local computed3 = Signals.createComputed(function(p)
		local localUserId = resolveLocalUserId(p) -- inferred equivalent call
		local fetchItem = dataResolver4.getAndFetchItem(localUserId)
		local data = fetchItem.data(p)

		if data == nil then
			return nil
		end

		local friends = data.friends or {}

		local filtered = Cryo.List.filter(friends, function(friend)
			return dataResolver2.getCachedItem(friend.id).data(p)
		end)

		return {
			friends = filtered,
			hasMore = data.hasMore,
			nextCursor = data.nextCursor,
		}
	end)

	local computed4 = Signals.createComputed(function(p)
		local localUserId = resolveLocalUserId(p) -- inferred equivalent call
		return dataResolver4.getCachedItem(localUserId).status(p)
	end)

	local function GetAllFriends()
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		dataResolver4.getAndFetchItem(localUserId)

		return computed3
	end

	local function GetAllFriendsStatus()
		return computed4
	end

	local function FetchMoreFriends()
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		local cachedItem = dataResolver4.getCachedItem(localUserId)
		local data = cachedItem.data(false)

		if data == nil or not data.hasMore or data.nextCursor == nil then
			return
		end

		if cachedItem.status(false) == DataStatus.NotReady then
			return
		end

		if dataResolver4.isRequestInQueueOrInFlight(localUserId) then
			return
		end

		dataResolver4.fetchItem(localUserId)
	end

	local function RefetchAllFriends()
		flag = true

		dataResolver4.fetchItem(resolveLocalUserId(false)) -- inferred equivalent call
	end

	local function GetIsFriendWith(p: string)
		return dataResolver2.getAndFetchItem(p)
	end

	local function GetFriendshipStatus(kind: string, p)
		if kind == "" then
			return nil
		end
		if p and p.skipFetch then
			return dataResolver3.getCachedItem(kind)
		end
		return dataResolver3.getAndFetchItem(kind)
	end

	local function UpdateFriendshipStatus(id: string, friendStatus) -- 7 equivalent calls inferred from this helper
		dataCache4.replaceItem(id, friendStatus)

		UpdateIsFriendsWith(id, friendStatus == Enum.FriendStatus.Friend)
	end

	local function handleFriendshipNotification(data)
		local eventType = data.eventType
		local friendStatus
		if eventType == EventType.Requested then
			friendStatus = if data.isLocalUserSender
				then Enum.FriendStatus.FriendRequestSent
				else Enum.FriendStatus.FriendRequestReceived
		elseif eventType == EventType.Created then
			friendStatus = Enum.FriendStatus.Friend
		elseif eventType == EventType.Destroyed or eventType == EventType.Declined then
			friendStatus = Enum.FriendStatus.NotFriend
		end

		if friendStatus then
			UpdateFriendshipStatus(data.otherUserId, friendStatus) -- inferred equivalent call
		end
	end

	local fn
	if FFlagFriendsStoresRealtimeListener then
		fn = FriendshipNotifications.observe(function()
			return resolveLocalUserId(false) -- inferred equivalent call
		end, handleFriendshipNotification)
	end

	local function RefetchFriendshipStatus(kind: string)
		if kind == "" then
			return
		end
		dataResolver3.fetchItem(kind)
	end

	local function RequestFriendship(p: string, p2: string?, p3, callback)
		local id
		if p3 and p3.isContact then
			id = Requests.RequestFriendshipFromContactId(p, callback)
		else
			id = Requests.RequestFriendshipFromUserId(p, p2, callback)
		end

		return id:andThen(function()
			UpdateFriendshipStatus(p, Enum.FriendStatus.FriendRequestSent) -- inferred equivalent call
		end)
			:catch(function(message)
				local firstErrorCode = if type(message) == "table" then message.firstErrorCode else nil

				if firstErrorCode == 5 then
					UpdateFriendshipStatus(p, Enum.FriendStatus.Friend) -- inferred equivalent call
				else
					error(message)
				end
			end)
	end

	local function AcceptFriendRequest(p: string)
		return Requests.AcceptFriendRequestFromUserId(p)
			:andThen(function()
				UpdateFriendshipStatus(p, Enum.FriendStatus.Friend) -- inferred equivalent call
			end)
			:catch(function(message)
				local firstErrorCode = if type(message) == "table" then message.firstErrorCode else nil

				if firstErrorCode == 5 then
					UpdateFriendshipStatus(p, Enum.FriendStatus.Friend) -- inferred equivalent call
				else
					error(message)
				end
			end)
	end

	local function DeclineFriendRequest(p: string)
		return Requests.DeclineFriendRequestFromUserId(p):andThen(function()
			UpdateFriendshipStatus(p, Enum.FriendStatus.NotFriend) -- inferred equivalent call
		end)
	end

	local function Unfriend(p: string)
		return Requests.UnfriendTargetUserId(p):andThen(function()
			UpdateFriendshipStatus(p, Enum.FriendStatus.NotFriend) -- inferred equivalent call
		end)
	end

	local function RefetchOnlineFriends()
		dataResolver.fetchItem(resolveLocalUserId(false)) -- inferred equivalent call
	end

	local function GetFriendsCountByUserId(p: string, userId)
		if userId and userId.skipFetch then
			return dataResolver5.getCachedItem(p)
		end
		return dataResolver5.getAndFetchItem(p)
	end

	local function RefreshFriendsCountByUserId(p: string)
		dataResolver5.fetchItem(p)
	end

	local function _fetchOnlineFriendsAsync(flag: boolean?)
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		return Requests.GetOnlineFriends(localUserId, flag)
			:andThen(function(p)
				local storedOnlineFriendRowsById = applyGetOnlineFriendsResponseBody(p)
				dataCache.replaceItems({ [localUserId] = storedOnlineFriendRowsById })
				return p or { data = nil }
			end)
			:catch(function(message)
				error(message)
			end)
	end

	local function _getCachedFriendsPresences()
		if not FFlagPresenceRefetchTelemetryEnabled then
			return nil
		end
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		local data = dataResolver.getCachedItem(localUserId).data(false)
		if data == nil then
			return nil
		end

		local result = {}
		for _, v in pairs(data) do
			if v then
				table.insert(result, {
					id = v.id,
					presence = presenceStore.GetPresenceByUserId(v.id, { skipFetch = true }).data(false),
				})
			end
		end
		return result
	end

	local function _getFetchedFriendIds()
		if not FFlagPresenceRefetchTelemetryEnabled then
			return nil
		end
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		local data = dataResolver.getCachedItem(localUserId).data(false)
		local data2 = dataResolver4.getCachedItem(localUserId).data(false)
		if data == nil and data2 == nil then
			return nil
		end

		local idSet = {}
		if data2 then
			for _, friend in data2.friends do
				idSet[friend.id] = true
			end
		end
		if data then
			for _, v in pairs(data) do
				if v then
					idSet[v.id] = true
				end
			end
		end
		return idSet
	end

	local function _updateFriendsPresences(items, options, _: string?)
		if not items then
			return
		end

		local options2 = options or {}

		local storedOnlineFriendRowsById = {}

		for _, item in pairs(items) do
			local id = normalizeId(item.userId) -- inferred equivalent call
			if id then
				local storedOnlineFriendRow = normalizeStoredOnlineFriendRow({
					id = id,
					sortScore = options2[id],
				})
				local presenceRawData = normalizePresenceRawData(item)
				storedOnlineFriendRowsById[id] = storedOnlineFriendRow
				updateOnlineFriendDependecies(id, presenceRawData) -- inferred equivalent call
			end
		end

		dataCache.updateItem(resolveLocalUserId(false), storedOnlineFriendRowsById) -- inferred equivalent call
	end

	local function clear()
		dataResolver.clear()
		dataResolver2.clear()
		dataResolver4.clear()
		dataResolver3.clear()
		dataResolver5.clear()
		table.clear(byUniverseId)
	end

	local function dispose()
		dataResolver.dispose()
		dataResolver2.dispose()
		dataResolver4.dispose()
		dataResolver3.dispose()
		dataResolver5.dispose()
		table.clear(byUniverseId)
		if fn then
			fn()
		end
	end

	return {
		GetOnlineFriends = GetOnlineFriends,
		GetOnlineFriendsStatus = GetOnlineFriendsStatus,
		RefetchOnlineFriends = RefetchOnlineFriends,
		GetOnlineFriendsByUniverseId = GetOnlineFriendsByUniverseId,
		GetAllFriends = GetAllFriends,
		GetAllFriendsStatus = GetAllFriendsStatus,
		FetchMoreFriends = FetchMoreFriends,
		RefetchAllFriends = RefetchAllFriends,
		GetIsFriendWith = GetIsFriendWith,
		UpdateIsFriendsWith = UpdateIsFriendsWith,
		GetFriendsCountByUserId = GetFriendsCountByUserId,
		RefreshFriendsCountByUserId = RefreshFriendsCountByUserId,
		clear = clear,
		dispose = dispose,
		_fetchOnlineFriendsAsync = _fetchOnlineFriendsAsync,
		_getCachedFriendsPresences = _getCachedFriendsPresences,
		_getFetchedFriendIds = _getFetchedFriendIds,
		_updateFriendsPresences = _updateFriendsPresences,
		GetFriendshipStatus = GetFriendshipStatus,
		UpdateFriendshipStatus = UpdateFriendshipStatus,
		RefetchFriendshipStatus = RefetchFriendshipStatus,
		RequestFriendship = RequestFriendship,
		AcceptFriendRequest = AcceptFriendRequest,
		DeclineFriendRequest = DeclineFriendRequest,
		Unfriend = Unfriend,
	}
end

return createFriendsStore