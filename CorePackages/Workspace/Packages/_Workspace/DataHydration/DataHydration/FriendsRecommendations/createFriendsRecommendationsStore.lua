local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Cryo = require(parent.Cryo)
local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local getLocalPlayerUserId = require(DataHydration.DataHydrationUtils).getLocalPlayerUserId
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore

local Requests = require(script.Parent.Requests)
local FriendsRecommendationsStoreTypes = require(script.Parent.FriendsRecommendationsStoreTypes)
local ContextType = require(script.Parent.Enums.ContextType)

local FFlagShowClassmatesOnPYMK = require(parent.SharedFlags.FFlagShowClassmatesOnPYMK)

local classmatesSet = {
	[ContextType.None] = true,
	[ContextType.MutualFriends] = true,
	[ContextType.Frequents] = true,
	[ContextType.Contacts] = true,
}

if FFlagShowClassmatesOnPYMK then
	classmatesSet[ContextType.Classmates] = true
end

local function resolveTargetUserId() -- 1 equivalent call inferred from this helper
	local currentUserId = LocalUserIdStore.getCurrentUserId(false)
	if currentUserId ~= "" then
		return currentUserId
	end
	local localPlayerUserId = getLocalPlayerUserId()
	return if localPlayerUserId then tostring(localPlayerUserId) else ""
end

local function normalizeRecommendation(data)
	local contactId = if data.contactId and data.contactId ~= "" then data.contactId else nil
	return {
		id = tostring(contactId or data.id),
		rank = data.rank or 0,
		hasIncomingFriendRequest = if data.friendRequest then true else false,
		type = contactId and "Contact" or "User",
		contactProps = {
			contactId = contactId,
			displayName = data.displayName,
			thumbnailEntities = data.thumbnailEntities,
		},
		contextProps = {
			contextType = if data.contextType and classmatesSet[data.contextType] then data.contextType else nil,

			mutualFriendsCount = data.mutualFriendsCount or data.mutualFriendsList and #data.mutualFriendsList or nil,
		},
	}
end

local function createFriendsRecommendationsStore()
	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		fetchFn = function(p: string, _)
			return Requests.GetFriendsRecommendations(resolveTargetUserId(), p) -- inferred equivalent call
				:andThen(function(p)
					local mapped
					if p.data then
						mapped = Cryo.List.map(p.data, normalizeRecommendation)
					end

					if mapped then
						table.sort(mapped, function(a, b)
							return (a.rank or 0) < (b.rank or 0)
						end)
					end

					return {
						data = mapped,
						recommendationRequestId = p.recommendationRequestId,
					}
				end)
		end,
	})

	local function getFriendsRecommendations(p: string, p2)
		if p2 and p2.skipFetch then
			return dataResolver.getCachedItem(p)
		end
		if p2 and p2.forceFetch and not dataResolver.isRequestInQueueOrInFlight(p) then
			dataResolver.fetchItem(p)
		end

		return dataResolver.getAndFetchItem(p)
	end

	local function refreshFriendsRecommendations(p: string)
		return dataResolver.fetchItem(p)
	end

	local function removeFriendsRecommendationByUserId(p: string, id: string)
		local data = dataResolver.getCachedItem(p).data(false)
		if data == nil or data.data == nil then
			return
		end
		local list = {}
		for _, v in data.data do
			if v.id ~= id then
				table.insert(list, v)
			end
		end
		dataCache.replaceItem(p, {
			data = list,
			recommendationRequestId = data.recommendationRequestId,
		})
	end

	local function clear()
		dataResolver.clear()
	end

	local function dispose()
		dataResolver.dispose()
	end

	return {
		getFriendsRecommendations = getFriendsRecommendations,
		refreshFriendsRecommendations = refreshFriendsRecommendations,
		removeFriendsRecommendationByUserId = removeFriendsRecommendationByUserId,
		clear = clear,
		dispose = dispose,
	}
end

return createFriendsRecommendationsStore