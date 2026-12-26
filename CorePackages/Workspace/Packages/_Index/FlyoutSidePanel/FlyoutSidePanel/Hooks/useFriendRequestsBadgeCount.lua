local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local React = require(parent.React)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useSignalState = require(parent.SignalsReact).useSignalState
local FriendsRequestsStore = require(parent.DataHydration.FriendsRequests).FriendsRequestsStore

local function useFriendRequestsBadgeCount(p: number)
	local result = useSelector(function(p)
		return p.LocalUserId
	end)
	local friendsRequestCount = React.useMemo(function()
		local friendsRequestCount = FriendsRequestsStore.get().getFriendsRequestCount({ skipFetch = true })
		return friendsRequestCount
	end, { result })
	local signalState = useSignalState(friendsRequestCount.data)
	return if signalState ~= nil then signalState else p
end

return useFriendRequestsBadgeCount