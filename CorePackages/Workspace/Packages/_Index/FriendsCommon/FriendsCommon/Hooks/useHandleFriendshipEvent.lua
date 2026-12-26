local FriendsCommon = script:FindFirstAncestor("FriendsCommon")
local parent = FriendsCommon.Parent

local React = require(parent.React)

local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local handleFriendshipEvent = require(FriendsCommon.EventHandlers.handleFriendshipEvent)

local function useHandleFriendshipEvent()
	local localUserId = useLocalUserId()

	local callback = React.useCallback(function(friendshipUpdate)
		handleFriendshipEvent({
			localUserId = localUserId,
			friendshipUpdate = friendshipUpdate,
		})
	end, {})

	return callback
end

return useHandleFriendshipEvent