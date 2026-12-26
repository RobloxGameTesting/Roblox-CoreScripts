local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local DataHydration = require(parent.DataHydration)
local Localization = require(parent.Localization)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local ConversationListTrailingItems = require(parent.AppChat.ConversationListTrailingItems)

local SuggestedUserTypes = require(script.Parent.SuggestedUserTypes)
local useFriendRequestSuggestions = require(script.Parent.useFriendRequestSuggestions)
local useInServerSuggestions = require(script.Parent.useInServerSuggestions)
local useIsUnderFriendCountThreshold = require(script.Parent.useIsUnderFriendCountThreshold)

local FIntFriendsChatSuggestedUsersFriendRequestCap = require(FriendsChat.Flags.FIntFriendsChatSuggestedUsersFriendRequestCap)
local FIntFriendsChatSuggestedUsersInServerCap = require(FriendsChat.Flags.FIntFriendsChatSuggestedUsersInServerCap)

local useLocalization = Localization.Hooks.useLocalization

local v = { sectionHeader = "Feature.AddFriends.Heading.AddFriends" }

local v2 = { skipFetch = true }

local items = table.freeze({})

local function isSameUserIdSet(a, b): boolean
	for k in a do
		if not b[k] then
			return false
		end
	end
	for k in b do
		if not a[k] then
			return false
		end
	end
	return true
end

local function useFriendUserIds(sortedUserIds)
	local text = table.concat(sortedUserIds, ",")

	local computed = React.useMemo(function()
		local friendsStore = DataHydration.Friends.FriendsStore.get()
		return Signals.createComputed(function(p)
			local sortedUserIdSet = {}
			for _, sortedUserId in sortedUserIds do
				local friendStatus = friendsStore.GetFriendshipStatus(sortedUserId, v2).data(p)
				if friendStatus == Enum.FriendStatus.Friend then
					sortedUserIdSet[sortedUserId] = true
				end
			end
			return sortedUserIdSet
		end, isSameUserIdSet)
	end, { text })
	return SignalsReact.useSignalState(computed)
end

local function useUserIdsSeenSinceMount(senderUserIds)
	local ref = React.useRef({})
	local ref2 = React.useRef({})
	local flag = false
	for _, senderUserId in senderUserIds do
		if not ref.current[senderUserId] then
			ref.current[senderUserId] = true
			flag = true
		end
	end
	if flag then
		local current = {}
		for k in ref.current do
			table.insert(current, k)
		end
		table.sort(current)
		ref2.current = current
	end
	return ref2.current
end

local function getSortedUserIds(items)
	local userIdSet = {}
	for _, item in items do
		for _, v in item do
			userIdSet[v.userId] = true
		end
	end
	local sortedUserIds = {}
	for sortedUserId in userIdSet do
		table.insert(sortedUserIds, sortedUserId)
	end
	table.sort(sortedUserIds)
	return sortedUserIds
end

local function keepShownItemsInPlace(items, items2, friendUserIds, value: number?)
	local v = value or math.huge
	local byUserId = {}
	for _, item in items do
		byUserId[item.userId] = item
	end
	local result = {}
	local userIdSet = {}
	local count = 0
	for _, item in items2 do
		local entry = byUserId[item.userId]
		if entry and count < v then
			count += 1
			table.insert(result, entry)
			userIdSet[item.userId] = true
		elseif friendUserIds[item.userId] then
			table.insert(result, item)
			userIdSet[item.userId] = true
		end
	end
	for _, item in items do
		if count >= v then
			break
		end
		if not userIdSet[item.userId] then
			count += 1
			table.insert(result, item)
		end
	end
	return result
end

local function toSourceItems(userIds)
	local sourceItems = {}
	for _, userId in userIds do
		table.insert(sourceItems, { userId = userId })
	end
	return sourceItems
end

local function appendSuggestedUsers(list, set, items, source)
	local result = {}
	for _, item in items do
		if not set[item.userId] then
			set[item.userId] = true
			table.insert(result, item)
			table.insert(
				list,
				ConversationListTrailingItems.suggestedUser({
					userId = item.userId,
					source = source,
					request = item.request,
				})
			)
		end
	end

	return result
end

local function useSuggestedUserItems(p)
	local localization = useLocalization(v)
	local isUnderFriendCountThreshold = useIsUnderFriendCountThreshold()

	local ref = React.useRef(false)
	local current = ref.current or isUnderFriendCountThreshold

	local friendRequestSuggestions = useFriendRequestSuggestions(FIntFriendsChatSuggestedUsersFriendRequestCap, current)
	local userIdsSeenSinceMount = useUserIdsSeenSinceMount(friendRequestSuggestions.senderUserIds)
	local inServerSuggestions = useInServerSuggestions(userIdsSeenSinceMount, current)
	local sourceItems = React.useMemo(function()
		return toSourceItems(inServerSuggestions.userIds)
	end, { inServerSuggestions.userIds })

	local ref2 = React.useRef({ friendRequest = {}, inServer = {} })
	local friendUserIds = useFriendUserIds(getSortedUserIds({
		ref2.current.friendRequest,
		ref2.current.inServer,
		friendRequestSuggestions.items,
		sourceItems,
	}))

	local v3 = current and p.hasFetchedAllConversations and not p.isSearchActive
	local isLoading = friendRequestSuggestions.isLoading or inServerSuggestions.isLoading
	local v4 = isLoading and not ref.current

	local sectionHeader = localization.sectionHeader
	local result = React.useMemo(
		function()
			if not v3 then
				return { items = items }
			end
			if v4 then
				local items2 = { ConversationListTrailingItems.sectionHeader("suggestedUsers", sectionHeader) }
				for i = 1, 2 do
					table.insert(items2, ConversationListTrailingItems.suggestedUserPlaceholder(i))
				end
				return { items = items2 }
			end
			if isLoading then
				return { items = items }
			end
			local current = ref2.current
			local items2 = {}
			local set = {}
			local friendRequest = appendSuggestedUsers(
				items2,
				set,
				keepShownItemsInPlace(friendRequestSuggestions.items, current.friendRequest, friendUserIds),
				"friendRequest"
			)
			for _, key in userIdsSeenSinceMount do
				set[key] = true
			end
			local inServer = appendSuggestedUsers(
				items2,
				set,
				keepShownItemsInPlace(
					sourceItems,
					current.inServer,
					friendUserIds,
					FIntFriendsChatSuggestedUsersInServerCap
				),
				"inServer"
			)
			local shown = { friendRequest = friendRequest, inServer = inServer }
			if #items2 == 0 then
				return { items = items, shown = shown }
			end
			table.insert(items2, 1, ConversationListTrailingItems.sectionHeader("suggestedUsers", sectionHeader))
			return { items = items2, shown = shown }
		end,
		{
			v3,
			isLoading,
			v4,
			friendRequestSuggestions,
			userIdsSeenSinceMount,
			sourceItems,
			friendUserIds,
			sectionHeader,
		}
	)

	React.useLayoutEffect(function()
		local shown = result.shown
		if shown == nil then
			return
		end
		ref2.current = shown
		if #result.items > 0 then
			ref.current = true
		end
	end, { result })

	local items2 = result.items
	local hasNewFriend = false
	for _, item in items2 do
		if item.kind == "suggestedUser" and friendUserIds[item.userId] then
			hasNewFriend = true
			break
		end
	end

	return React.useMemo(function()
		return { items = items2, hasNewFriend = hasNewFriend }
	end, { items2, hasNewFriend })
end

return useSuggestedUserItems