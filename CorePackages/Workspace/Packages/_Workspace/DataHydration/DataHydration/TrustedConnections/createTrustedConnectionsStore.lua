local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local Promise = require(parent.Promise)
local Cryo = require(parent.Cryo)

local Requests = require(DataHydration.TrustedConnections.Requests)
local TrustedConnectionStatus = require(DataHydration.TrustedConnections.Enums.TrustedConnectionStatus)

local createTrustedConnectionEventListener = require(DataHydration.TrustedConnections.createTrustedConnectionEventListener)
local createFriendshipEventListener = require(DataHydration.TrustedConnections.createFriendshipEventListener)
local getLocalPlayerUserId = require(DataHydration.DataHydrationUtils).getLocalPlayerUserId
local mergeListsWithoutDuplicates = require(DataHydration.DataHydrationUtils).mergeListsWithoutDuplicates
local FFlagConnectionManagementChips = require(parent.SharedFlags).FFlagConnectionManagementChips

local FFlagAddFriendsPageTrustedFriendRequestSection = require(parent.SharedFlags).FFlagAddFriendsPageTrustedFriendRequestSection

local FIntTrustedFriendRequestsPageSize = require(parent.SharedFlags).FIntTrustedFriendRequestsPageSize
local FFlagProfileTFCardUseQrScanContext = require(parent.SharedFlags).FFlagProfileTFCardUseQrScanContext
local FFlagTrustedFriendCandidatesSection = require(parent.SharedFlags).FFlagTrustedFriendCandidatesSection

local defineFastInt = game:DefineFastInt("TrustedConnectionsStoreDataTtlSec", 0)

game:DefineFastInt("TrustedConnectionsStoreProcessDelaySec", 1)
local function fn() -- 3 equivalent calls inferred from this helper
	return game:GetFastInt("TrustedConnectionsStoreProcessDelaySec")
end

game:DefineFastInt("TrustedConnectionsStoreIncomingRequestsProcessDelaySec", 0)
local function fn2() -- 2 equivalent calls inferred from this helper
	return game:GetFastInt("TrustedConnectionsStoreIncomingRequestsProcessDelaySec")
end

local defineFastInt2 = game:DefineFastInt("TrustedFriendCandidatesPageSize", 20)

local depth = game:DefineFastInt("TrustedFriendCandidatesMaxReadsPerFetch", 5)

local byState = {
	None = TrustedConnectionStatus.Friends,
	RequestSent = TrustedConnectionStatus.RequestSent,
	RequestReceived = TrustedConnectionStatus.RequestReceived,
}

local function createTrustedConnectionsStore()
	local defineFastInt3 = if defineFastInt > 0 then defineFastInt else math.huge

	local dataCache = createDataCache(defineFastInt3)
	local dataCache2 = createDataCache(defineFastInt3)

	local dataCache3 = if FFlagConnectionManagementChips then createDataCache(defineFastInt3) else nil

	local dataCache4 = if FFlagAddFriendsPageTrustedFriendRequestSection then createDataCache(defineFastInt3) else nil

	local dataCache5 = if FFlagAddFriendsPageTrustedFriendRequestSection then createDataCache(defineFastInt3) else nil

	local flag = false

	local dataCache6 = if FFlagTrustedFriendCandidatesSection then createDataCache(defineFastInt3) else nil
	local v = if FFlagTrustedFriendCandidatesSection then false else nil
	local fn3 = if FFlagAddFriendsPageTrustedFriendRequestSection
		then function(id: string)
			local localPlayerUserId = tostring(getLocalPlayerUserId())
			local data = dataCache4.getItem(localPlayerUserId).data(false)
			if not data then
				return
			end
			local requests = data.requests
			if not requests then
				return
			end

			local v = {
				id = id,
				isUnseen = true,
			}
			local requests2 = mergeListsWithoutDuplicates({ v }, requests, "id")
			if #requests2 == #requests then
				return
			end

			dataCache4.replaceItem(localPlayerUserId, {
				requests = requests2,
				nextPageCursor = data.nextPageCursor,
				hasMore = data.hasMore,
			})

			local data2 = dataCache5.getItem(localPlayerUserId).data(false)
			if data2 then
				dataCache5.replaceItem(localPlayerUserId, math.max(data2 + 1, 0))
			end
		end
		else nil

	local fn4 = if FFlagAddFriendsPageTrustedFriendRequestSection
		then function(id: string)
			local localPlayerUserId = tostring(getLocalPlayerUserId())
			local data = dataCache4.getItem(localPlayerUserId).data(false)
			if not data then
				return
			end
			local requests = data.requests
			if not requests then
				return
			end

			local filtered = Cryo.List.filter(requests, function(request)
				return request.id ~= id
			end)
			if #filtered == #requests then
				return
			end

			dataCache4.replaceItem(localPlayerUserId, {
				requests = filtered,
				nextPageCursor = data.nextPageCursor,
				hasMore = data.hasMore,
			})

			local data2 = dataCache5.getItem(localPlayerUserId).data(false)
			if data2 then
				dataCache5.replaceItem(localPlayerUserId, math.max(data2 - 1, 0))
			end
		end
		else nil

	local fn5 = if FFlagTrustedFriendCandidatesSection
		then function(id: string)
			local localPlayerUserId = tostring(getLocalPlayerUserId())
			local data = dataCache6.getItem(localPlayerUserId).data(false)
			if not data then
				return
			end

			local filtered = Cryo.List.filter(data.candidates, function(candidate)
				return candidate.id ~= id
			end)
			if #filtered == #data.candidates then
				return
			end

			dataCache6.replaceItem(localPlayerUserId, {
				candidates = filtered,
				nextPageCursor = data.nextPageCursor,
				hasMore = data.hasMore,
			})
		end
		else nil

	local dataResolver = if FFlagConnectionManagementChips
		then createDataResolver({
			cache = dataCache3,
			supportsMultiGet = false,
			queueProcessDelaySec = fn(), -- inferred equivalent call
			replaceItems = true,

			fetchFn = function(p: string)
				return Requests.GetUserTrustedConnections(p):andThen(function(p)
					local pageItems = p.PageItems or {}
					return Cryo.List.map(pageItems, function(pageItem)
						return { id = tostring(pageItem.id) }
					end)
				end)
			end,
		})
		else nil

	local trustedConnectionEventListener = createTrustedConnectionEventListener(
		function(key: string, p)
			dataCache.updateItems({ [key] = p })

			dataCache2.updateItems({
				[key] = p == TrustedConnectionStatus.TrustedFriends,
			})

			if FFlagAddFriendsPageTrustedFriendRequestSection and p == TrustedConnectionStatus.RequestReceived then
				fn3(key)
			end

			if FFlagTrustedFriendCandidatesSection and p == TrustedConnectionStatus.TrustedFriends then
				fn5(key)
			end

			if FFlagConnectionManagementChips then
				local localPlayerUserId = getLocalPlayerUserId()
				if localPlayerUserId then
					dataResolver.fetchItem(tostring(localPlayerUserId))
				end
			end
		end
	)

	local friendshipEventListener = if FFlagAddFriendsPageTrustedFriendRequestSection
		then createFriendshipEventListener(function(key: string, p)
			dataCache.updateItems({ [key] = p })

			dataCache2.updateItems({
				[key] = p == TrustedConnectionStatus.TrustedFriends,
			})

			if p == TrustedConnectionStatus.NotFriends then
				fn4(key)

				if FFlagTrustedFriendCandidatesSection then
					fn5(key)
				end
			end
		end)
		else nil

	local dataResolver2 = createDataResolver({
		cache = dataCache2,
		queueProcessDelaySec = fn(), -- inferred equivalent call
		fetchFn = function(p)
			local keys = Cryo.Dictionary.keys(p)
			return Requests.MultiGetUsersAreTrustedConnections(keys):andThen(function(p)
				local foldLeft = Cryo.List.foldLeft(p, function(dict, p)
					dict[tostring(p)] = true
					return dict
				end, {})

				return Cryo.List.foldLeft(keys, function(dict, key)
					dict[tostring(key)] = foldLeft[key] or false
					return dict
				end, {})
			end)
		end,
	})

	local dataResolver3 = createDataResolver({
		cache = dataCache,
		queueProcessDelaySec = fn(), -- inferred equivalent call
		fetchFn = function(p)
			local keys = Cryo.Dictionary.keys(p)
			local foldLeft = Cryo.List.foldLeft(keys, function(list, key)
				table.insert(
					list,
					Requests.GetUserTrustedConnectionStatus(key):andThen(function(p)
						return { [key] = p }
					end)
				)

				return list
			end, {})

			return Promise.all(foldLeft):andThen(function(list)
				return Cryo.Dictionary.join(table.unpack(list))
			end)
		end,
	})

	local dataResolver4 = if FFlagAddFriendsPageTrustedFriendRequestSection
		then createDataResolver({
			cache = dataCache4,
			supportsMultiGet = false,
			replaceItems = true,
			queueProcessDelaySec = fn2(), -- inferred equivalent call
			fetchFn = function(_: string, p)
				local data = if flag then nil else p.data(false)
				flag = false

				local nextPageCursor = if data then data.nextPageCursor else nil

				return Requests.GetTrustedFriendRequests(nextPageCursor, FIntTrustedFriendRequestsPageSize)
					:andThen(function(p)
						local data2 = if p then p.data else nil
						local mapped = Cryo.List.map(data2 or {}, function(p)
							return {
								id = tostring(p.senderId),
								isUnseen = p.isUnseen,
							}
						end)

						local requests = if data then data.requests else nil
						local nextPageCursor = if p then p.nextPageCursor else nil
						return {
							requests = mergeListsWithoutDuplicates(requests, mapped, "id"),
							nextPageCursor = nextPageCursor,
							hasMore = nextPageCursor ~= nil,
						}
					end)
			end,
		})
		else nil

	local dataResolver5 = if FFlagAddFriendsPageTrustedFriendRequestSection
		then createDataResolver({
			cache = dataCache5,
			supportsMultiGet = false,
			replaceItems = true,
			queueProcessDelaySec = fn2(), -- inferred equivalent call
			fetchFn = function(_: string)
				return Requests.GetTrustedFriendRequestsCount():andThen(function(p)
					return if p then p.count else 0
				end)
			end,
		})
		else nil

	local function fetchTrustedFriendCandidatesPage(nextPageCursor: string?, depth: number) -- 1 equivalent call inferred from this helper
		return Requests.GetTrustedFriendCandidates(nextPageCursor, defineFastInt2)
			:andThen(function(p)
				local pageItems = if p and p.PageItems then p.PageItems else {}
				local nextCursor = if p then p.NextCursor else nil
				local candidates = {}
				local statuses = {}
				for _, pageItem in pageItems do
					local userId = tostring(pageItem.userId)
					table.insert(candidates, { id = userId })
					statuses[userId] = byState[pageItem.state]
				end

				if #candidates == 0 and nextCursor ~= nil and depth > 1 then
					return fetchTrustedFriendCandidatesPage(nextCursor, depth - 1)
				end

				return {
					candidates = candidates,
					statuses = statuses,
					nextPageCursor = nextCursor,
				}
			end)
	end

	local function applyTrustedFriendCandidatesPage(data, data2)
		dataCache.updateItems(data.statuses)

		return {
			candidates = mergeListsWithoutDuplicates(if data2 then data2.candidates else nil, data.candidates, "id"),
			nextPageCursor = data.nextPageCursor,
			hasMore = data.nextPageCursor ~= nil,
		}
	end

	local dataResolver6 = if FFlagTrustedFriendCandidatesSection
		then createDataResolver({
			cache = dataCache6,
			supportsMultiGet = false,
			replaceItems = true,
			fetchFn = function(_: string, p)
				local v2 = v
				v = false

				local data = if v2 then nil else p.data(false)
				local nextPageCursor = if data then data.nextPageCursor else nil

				return fetchTrustedFriendCandidatesPage(nextPageCursor, depth):andThen( -- inferred equivalent call
					function(data)
						local data2 = if v2 then nil else p.data(false)
						return applyTrustedFriendCandidatesPage(data, data2)
					end
				)
			end,
		})
		else nil

	local function getStatus(p: string)
		return dataResolver3.getAndFetchItem(p)
	end

	local function getIsTrustedConnection(p: string)
		return dataResolver2.getAndFetchItem(p)
	end

	local fn6 = if FFlagConnectionManagementChips
		then function()
			local localPlayerUserId = getLocalPlayerUserId()
			return dataResolver.getAndFetchItem(tostring(localPlayerUserId))
		end
		else nil

	local fn7 = if FFlagAddFriendsPageTrustedFriendRequestSection
		then function()
			local localPlayerUserId = tostring(getLocalPlayerUserId())
			dataResolver5.fetchItem(localPlayerUserId)
		end
		else nil

	local fn8 = if FFlagAddFriendsPageTrustedFriendRequestSection
		then function(p)
			if p and p.forceFetch then
				fn7()
			end

			local localPlayerUserId = getLocalPlayerUserId()
			return dataResolver5.getAndFetchItem(tostring(localPlayerUserId))
		end
		else nil

	local fn9 = if FFlagAddFriendsPageTrustedFriendRequestSection
		then function()
			local localPlayerUserId = tostring(getLocalPlayerUserId())
			local data = dataCache4.getItem(localPlayerUserId).data(false)
			if data and not data.hasMore then
				return
			end
			dataResolver4.fetchItem(localPlayerUserId)
		end
		else nil

	local fn10 = if FFlagAddFriendsPageTrustedFriendRequestSection
		then function()
			flag = true

			local localPlayerUserId = tostring(getLocalPlayerUserId())
			dataResolver4.fetchItem(localPlayerUserId)
		end
		else nil

	local fn11 = if FFlagAddFriendsPageTrustedFriendRequestSection
		then function(p)
			if p and p.forceFetch then
				fn10()
			end

			local localPlayerUserId = getLocalPlayerUserId()
			return dataResolver4.getAndFetchItem(tostring(localPlayerUserId))
		end
		else nil

	local fn12 = if FFlagTrustedFriendCandidatesSection
		then function()
			v = true

			local localPlayerUserId = tostring(getLocalPlayerUserId())

			dataResolver6.refetchItem(localPlayerUserId)
		end
		else nil

	local fn13 = if FFlagTrustedFriendCandidatesSection
		then function(p)
			if p and p.forceFetch then
				fn12()
			end

			local localPlayerUserId = getLocalPlayerUserId()
			return dataResolver6.getAndFetchItem(tostring(localPlayerUserId))
		end
		else nil

	local fn14 = if FFlagTrustedFriendCandidatesSection
		then function()
			local localPlayerUserId = tostring(getLocalPlayerUserId())
			local data = dataCache6.getItem(localPlayerUserId).data(false)
			if data and not data.hasMore then
				return
			end
			dataResolver6.fetchItem(localPlayerUserId)
		end
		else nil

	local fn15 = if FFlagTrustedFriendCandidatesSection
		then function(p: string)
			return dataResolver3.refetchItem(p)
		end
		else nil

	local function sendTrustedConnectionRequest(key: string, p: string?)
		return Requests.PostUserSendTrustedConnectionRequest(key, p):andThen(function(p)
			if FFlagProfileTFCardUseQrScanContext and p and p.responseBody and p.responseBody.success == false then
				return Promise.reject("Trusted connection request was not sent")
			end
			dataCache.updateItems({ [key] = TrustedConnectionStatus.RequestSent })
			return nil
		end)
	end

	local function acceptTrustedConnectionRequest(key: string)
		return Requests.PostUserAcceptTrustedConnectionRequest(key):andThen(function()
			dataCache.updateItems({ [key] = TrustedConnectionStatus.TrustedFriends })

			dataCache2.updateItems({ [key] = true })

			if FFlagAddFriendsPageTrustedFriendRequestSection then
				fn4(key)
			end

			if FFlagTrustedFriendCandidatesSection then
				fn5(key)
			end
		end)
	end

	local function ignoreTrustedConnectionRequest(key: string)
		return Requests.PostUserIgnoreTrustedConnectionRequest(key):andThen(function()
			dataCache.updateItems({ [key] = TrustedConnectionStatus.RequestIgnored })

			if FFlagAddFriendsPageTrustedFriendRequestSection then
				fn4(key)
			end
		end)
	end

	local fn16 = if FFlagAddFriendsPageTrustedFriendRequestSection
		then function()
			return Requests.PostUserIgnoreAllTrustedFriendRequests():andThen(function()
				local localPlayerUserId = tostring(getLocalPlayerUserId())
				dataCache4.replaceItem(localPlayerUserId, {
					requests = {},
					nextPageCursor = nil,
					hasMore = false,
				})
				dataCache5.replaceItem(localPlayerUserId, 0)

				if FFlagTrustedFriendCandidatesSection then
					dataResolver3.clear()
				end
			end)
		end
		else nil

	local function removeTrustedConnectionRequest(key: string)
		return Requests.PostUserRemoveTrustedConnection(key):andThen(function()
			dataCache.updateItems({ [key] = TrustedConnectionStatus.RequestReceived })

			dataCache2.updateItems({ [key] = false })
		end)
	end

	local function createTrustedFriendLink(p: string)
		return Requests.PostUserCreateTrustedFriendLink(p)
	end

	local function validateTrustedFriendLink(p: string, p2)
		return Requests.PostUserValidateTrustedFriendLink(p, p2)
	end

	local function addTrustedFriendFromLink(p: string, p2)
		return Requests.PostUserAddTrustedFriendFromLink(p, p2)
	end

	local function clear()
		dataCache.clear()
		dataCache2.clear()
		dataResolver2.clear()
		dataResolver3.clear()

		if FFlagConnectionManagementChips then
			dataCache3.clear()
			dataResolver.clear()
		end

		if FFlagAddFriendsPageTrustedFriendRequestSection then
			dataCache4.clear()
			dataResolver4.clear()
			dataCache5.clear()
			dataResolver5.clear()
		end

		if FFlagTrustedFriendCandidatesSection then
			dataCache6.clear()
			dataResolver6.clear()
		end
	end

	local function dispose()
		dataCache.dispose()
		dataCache2.dispose()
		dataResolver2.dispose()
		dataResolver3.dispose()
		trustedConnectionEventListener()
		if FFlagAddFriendsPageTrustedFriendRequestSection then
			friendshipEventListener()
		end
		if FFlagConnectionManagementChips then
			dataCache3.dispose()
			dataResolver.dispose()
		end

		if FFlagAddFriendsPageTrustedFriendRequestSection then
			dataCache4.dispose()
			dataResolver4.dispose()
			dataCache5.dispose()
			dataResolver5.dispose()
		end

		if FFlagTrustedFriendCandidatesSection then
			dataCache6.dispose()
			dataResolver6.dispose()
		end
	end

	return {
		getStatus = getStatus,
		getIsTrustedConnection = getIsTrustedConnection,
		getUserTrustedConnections = if FFlagConnectionManagementChips then fn6 else nil,
		getTrustedFriendRequests = if FFlagAddFriendsPageTrustedFriendRequestSection then fn11 else nil,

		getTrustedFriendRequestsCount = if FFlagAddFriendsPageTrustedFriendRequestSection then fn8 else nil,

		loadMoreTrustedFriendRequests = if FFlagAddFriendsPageTrustedFriendRequestSection then fn9 else nil,

		refetchTrustedFriendRequests = if FFlagAddFriendsPageTrustedFriendRequestSection then fn10 else nil,

		refetchTrustedFriendRequestsCount = if FFlagAddFriendsPageTrustedFriendRequestSection then fn7 else nil,

		getTrustedFriendCandidates = if FFlagTrustedFriendCandidatesSection then fn13 else nil,

		loadMoreTrustedFriendCandidates = if FFlagTrustedFriendCandidatesSection then fn14 else nil,

		refetchTrustedFriendCandidates = if FFlagTrustedFriendCandidatesSection then fn12 else nil,

		refetchStatus = if FFlagTrustedFriendCandidatesSection then fn15 else nil,

		sendTrustedConnectionRequest = sendTrustedConnectionRequest,
		acceptTrustedConnectionRequest = acceptTrustedConnectionRequest,
		ignoreTrustedConnectionRequest = ignoreTrustedConnectionRequest,
		ignoreAllTrustedFriendRequests = if FFlagAddFriendsPageTrustedFriendRequestSection then fn16 else nil,

		removeTrustedConnectionRequest = removeTrustedConnectionRequest,
		createTrustedFriendLink = createTrustedFriendLink,
		validateTrustedFriendLink = validateTrustedFriendLink,
		addTrustedFriendFromLink = addTrustedFriendFromLink,
		clear = clear,
		dispose = dispose,
	}
end

return createTrustedConnectionsStore