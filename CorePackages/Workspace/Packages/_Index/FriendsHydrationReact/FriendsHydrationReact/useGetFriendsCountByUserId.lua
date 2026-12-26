local FriendsHydrationReact = script:FindFirstAncestor("FriendsHydrationReact")
local parent = FriendsHydrationReact.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Signals = require(parent.Signals)
local DataHydration = require(parent.DataHydration)

local friendsStore = DataHydration.Friends.FriendsStore.get()
local DataStatus = DataHydration.DataStatus

local function useGetFriendsCountByUserId(p: string?, userId)
	local text = if p then tostring(p) else ""

	local friendsCount = React.useMemo(function()
		if text == "" then
			return nil
		end
		return friendsStore.GetFriendsCountByUserId(text, userId)
	end, { text, userId })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return if friendsCount then friendsCount.data(p) else nil
		end)
	end, { friendsCount })

	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			return if friendsCount then friendsCount.status(p) else DataStatus.NotReady
		end)
	end, { friendsCount })

	local signalState = SignalsReact.useSignalState(computed)
	local signalState2 = SignalsReact.useSignalState(computed2)

	return signalState, signalState2
end

return useGetFriendsCountByUserId