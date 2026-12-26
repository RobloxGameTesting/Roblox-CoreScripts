local FriendsHydrationReact = script:FindFirstAncestor("FriendsHydrationReact")
local parent = FriendsHydrationReact.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Signals = require(parent.Signals)
local DataHydration = require(parent.DataHydration)

local friendsStore = DataHydration.Friends.FriendsStore.get()

local function useGetOnlineFriendsByUniverseId(p: string)
	local onlineFriends = React.useMemo(function()
		return friendsStore.GetOnlineFriendsByUniverseId(p)
	end, { p })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return onlineFriends(p)
		end)
	end, { onlineFriends })

	local onlineFriendsStatus = React.useMemo(function()
		return friendsStore.GetOnlineFriendsStatus()
	end, {})

	local signalState = SignalsReact.useSignalState(computed)
	local signalState2 = SignalsReact.useSignalState(onlineFriendsStatus)

	return signalState, signalState2
end

return useGetOnlineFriendsByUniverseId