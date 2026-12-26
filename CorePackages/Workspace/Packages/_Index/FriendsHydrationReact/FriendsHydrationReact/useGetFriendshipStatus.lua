local FriendsHydrationReact = script:FindFirstAncestor("FriendsHydrationReact")
local parent = FriendsHydrationReact.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Signals = require(parent.Signals)
local DataHydration = require(parent.DataHydration)

local friendsStore = DataHydration.Friends.FriendsStore.get()
local DataStatus = DataHydration.DataStatus

local function useGetFriendshipStatus(p: string?, p2)
	local text = if p then tostring(p) else ""

	local friendshipStatus = React.useMemo(function()
		if text == "" then
			return nil
		end
		return friendsStore.GetFriendshipStatus(text, p2)
	end, { text, p2 })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return if friendshipStatus then friendshipStatus.data(p) else nil
		end)
	end, { friendshipStatus })

	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			return if friendshipStatus then friendshipStatus.status(p) else DataStatus.NotReady
		end)
	end, { friendshipStatus })

	local signalState = SignalsReact.useSignalState(computed)
	local signalState2 = SignalsReact.useSignalState(computed2)

	return signalState, signalState2
end

return useGetFriendshipStatus