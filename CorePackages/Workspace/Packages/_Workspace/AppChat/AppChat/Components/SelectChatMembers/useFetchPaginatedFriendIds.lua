local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local UserProfiles = require(parent.UserProfiles)

local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local FriendsCommon = require(parent.FriendsCommon)
local useFriendsListOrderedByPresence = FriendsCommon.Hooks.useFriendsListOrderedByPresence

function useFetchPaginatedFriendIds()
	local userId = useLocalUserId()
	local ref = React.useRef({})

	local friendsListOrderedByPresence = useFriendsListOrderedByPresence({
		userId = userId,
		pageSize = 50,
	})
	local joined = Cryo.List.join(
		friendsListOrderedByPresence.onlineFriends,
		friendsListOrderedByPresence.offlineFriends
	)
	local mapped = Cryo.List.map(joined, function(p)
		return p.id
	end)
	local set = Cryo.List.toSet(ref.current)
	local filtered = Cryo.List.filter(mapped, function(key)
		return not set[key]
	end)
	if #filtered > 0 then
		local userProfileStore = UserProfiles.Stores.UserProfileStore.get()

		userProfileStore.fetchNamesByUserIds(filtered)
	end
	ref.current = mapped

	return
		ref.current,
		friendsListOrderedByPresence.fetchMoreFriends,
		friendsListOrderedByPresence.isEndOfList,
		friendsListOrderedByPresence
end

return useFetchPaginatedFriendIds