local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)
local FriendRequests = require(parent.FriendRequests)

local SuggestedUserTypes = require(script.Parent.SuggestedUserTypes)

local useGetFriendRequestsList = FriendRequests.useGetFriendRequestsList

local friendsStore = DataHydration.Friends.FriendsStore.get()

local v = { skipFetch = true }

local function useFriendRequestSuggestions(p: number, flag: boolean)
	local getFriendRequestsList, isLoading = useGetFriendRequestsList(if flag then nil else v)

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local getFriendRequests = {}
			for _, getFriendRequest in getFriendRequestsList do
				local friendStatus = friendsStore.GetFriendshipStatus(getFriendRequest.id, v).data(p)
				if friendStatus == nil or friendStatus == Enum.FriendStatus.FriendRequestReceived then
					table.insert(getFriendRequests, getFriendRequest)
				end
			end
			return getFriendRequests
		end)
	end, { getFriendRequestsList })
	local signalState = SignalsReact.useSignalState(computed)

	return React.useMemo(function()
		local items = {}
		local senderUserIds = {}
		for i, request in signalState do
			if i <= p then
				table.insert(items, { userId = request.id, request = request })
			end
			table.insert(senderUserIds, request.id)
		end
		return { items = items, isLoading = isLoading, senderUserIds = senderUserIds }
	end, { signalState, isLoading, p })
end

return useFriendRequestSuggestions