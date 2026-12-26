local FriendsHydrationReact = script:FindFirstAncestor("FriendsHydrationReact")
local parent = FriendsHydrationReact.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)

local friendsStore = DataHydration.Friends.FriendsStore.get()

local function useGetAllFriends()
	local allFriends = React.useMemo(function()
		return friendsStore.GetAllFriends()
	end, {})
	local allFriendsStatus = React.useMemo(function()
		return friendsStore.GetAllFriendsStatus()
	end, {})

	local signalState = SignalsReact.useSignalState(allFriends)
	local signalState2 = SignalsReact.useSignalState(allFriendsStatus)

	local callback = React.useCallback(function()
		friendsStore.FetchMoreFriends()
	end, {})

	return signalState, signalState2, callback
end

return useGetAllFriends