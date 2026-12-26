local FriendsHydrationReact = script:FindFirstAncestor("FriendsHydrationReact")
local parent = FriendsHydrationReact.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Signals = require(parent.Signals)
local DataHydration = require(parent.DataHydration)

local friendsStore = DataHydration.Friends.FriendsStore.get()
local DataStatus = DataHydration.DataStatus

local function useGetIsFriendWith(p: string?)
	local text = if p then tostring(p) else ""

	local isFriendWith = React.useMemo(function()
		if text == "" then
			return nil
		end
		return friendsStore.GetIsFriendWith(text)
	end, { text })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return if isFriendWith then isFriendWith.data(p) else nil
		end)
	end, { isFriendWith })

	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			return if isFriendWith then isFriendWith.status(p) else DataStatus.NotReady
		end)
	end, { isFriendWith })

	local signalState = SignalsReact.useSignalState(computed)
	local signalState2 = SignalsReact.useSignalState(computed2)

	return signalState, signalState2
end

return useGetIsFriendWith