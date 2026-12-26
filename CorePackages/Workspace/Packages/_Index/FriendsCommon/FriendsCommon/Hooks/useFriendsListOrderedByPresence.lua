local FriendsCommon = script:FindFirstAncestor("FriendsCommon")
local parent = FriendsCommon.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local GraphQLServer = require(parent.GraphQLServer)

local presenceType = GraphQLServer.types.PresenceType

local useSignalState = require(parent.SignalsReact).useSignalState
local DataHydration = require(parent.DataHydration)

local usePresenceImpressionEvents = require(script.Parent.usePresenceImpressionEvents)

local defineFastFlag = game:DefineFastFlag("UseFriendsListOrderedByIdPresenceImpressionEventsEnabled", false)

local defineFastFlag2 = game:DefineFastFlag("FriendsListStableEmptyOnlineFriends", false)

local friendsStore = DataHydration.Friends.FriendsStore.get()

local v = table.freeze({})

local function fn(p) -- 1 equivalent call inferred from this helper
	return Cryo.List.map(p, function(p)
		if p.presence and p.presence.userPresenceType == presenceType.InGame and p.presence.universeId == "" then
			local joined = Cryo.Dictionary.join(p.presence, { userPresenceType = presenceType.Online })
			return Cryo.Dictionary.join(p, { presence = joined })
		end
		return p
	end)
end

local function fn2(items, friends)
	local presencesById = {}

	for _, item in items do
		presencesById[item.id] = item.presence
	end

	local filtered = Cryo.List.filter(friends or {}, function(option)
		return not presencesById[option.id]
	end)

	local sorted = Cryo.List.sort(items, function(a, b)
		return a.sortScore > b.sortScore
	end)

	return sorted, filtered
end

local function useFriendsListOrderedByPresence(_)
	local onlineFriends = React.useMemo(function()
		return friendsStore.GetOnlineFriends()
	end, {})

	local signalState = useSignalState(onlineFriends)

	local allFriends = React.useMemo(function()
		return friendsStore.GetAllFriends()
	end, {})

	local signalState2 = useSignalState(allFriends)

	local allFriendsStatus = React.useMemo(function()
		return friendsStore.GetAllFriendsStatus()
	end, {})

	local signalState3 = useSignalState(allFriendsStatus)

	local friends = signalState2 and signalState2.friends or nil
	local hasMore = signalState2 and signalState2.hasMore or nil

	local v2 = signalState or (if defineFastFlag2 then v else {})

	local fetchMoreFriends = React.useCallback(function()
		if not hasMore then
			return
		end
		friendsStore.FetchMoreFriends()
	end, { hasMore })

	local function refreshFriendsData()
		friendsStore.RefetchOnlineFriends()
		friendsStore.RefetchAllFriends()
	end

	local onlineFriends2, offlineFriends = React.useMemo(function()
		return fn2(fn(v2), friends) -- inferred equivalent call
	end, { v2, friends })

	if defineFastFlag then
		usePresenceImpressionEvents(v2)
	end

	return {
		onlineFriends = onlineFriends2,
		offlineFriends = offlineFriends,
		fetchMoreFriends = fetchMoreFriends,
		refreshFriendsData = refreshFriendsData,
		isEndOfList = not hasMore,
		isLoading = signalState2 == nil and signalState3 == DataHydration.DataStatus.NotReady,
	}
end

return useFriendsListOrderedByPresence