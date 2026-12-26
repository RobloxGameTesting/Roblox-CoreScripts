local FriendRequests = script:FindFirstAncestor("FriendRequests")
local parent = FriendRequests.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)
local FriendsRequests = require(parent.DataHydration.FriendsRequests)

local friendsRequestsStore = FriendsRequests.FriendsRequestsStore.get()
local DataStatus = DataHydration.DataStatus

local v = { skipFetch = true }

local function useGetFriendRequestsList(p)
	local skipFetch = p ~= nil and p.skipFetch == true
	local forceFetch = p == nil or p.forceFetch == true

	local friendsRequests = React.useMemo(function()
		return friendsRequestsStore.getFriendsRequests(v)
	end, {})

	React.useEffect(function()
		if not skipFetch then
			friendsRequestsStore.getFriendsRequests({ forceFetch = forceFetch })
		end
	end, { skipFetch, forceFetch })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local data = friendsRequests.data(p)
			return if data then data.requests else {}
		end)
	end, { friendsRequests })

	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			return friendsRequests.status(p) == DataStatus.NotReady
		end)
	end, { friendsRequests })

	local signalState = SignalsReact.useSignalState(computed)
	local signalState2 = SignalsReact.useSignalState(computed2)

	local callback = React.useCallback(function()
		friendsRequestsStore.fetchMoreFriendsRequests()
	end, {})

	return signalState, signalState2, callback
end

return useGetFriendRequestsList