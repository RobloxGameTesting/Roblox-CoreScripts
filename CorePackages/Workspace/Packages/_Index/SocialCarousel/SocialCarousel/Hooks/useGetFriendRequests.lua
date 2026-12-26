local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local FriendsRequests = require(parent.DataHydration.FriendsRequests)

local friendsStore = DataHydration.Friends.FriendsStore.get()
local friendsRequestsStore = FriendsRequests.FriendsRequestsStore.get()

local v = { skipFetch = true }
local function useGetFriendRequests(flag: boolean?)
	local friendsRequests = React.useMemo(function()
		return if flag ~= false then friendsRequestsStore.getFriendsRequests() else nil
	end, { flag })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local data = if friendsRequests then friendsRequests.data(p) else nil
			if not data then
				return {}
			end

			local requests = {}

			for _, request in data.requests do
				local friendshipStatus = friendsStore.GetFriendshipStatus(request.id, v)
				local friendStatus = if friendshipStatus then friendshipStatus.data(p) else nil

				if friendStatus == nil or friendStatus == Enum.FriendStatus.FriendRequestReceived then
					table.insert(requests, request)
				end
			end

			return requests
		end)
	end, { friendsRequests })
	return SignalsReact.useSignalState(computed)
end

return useGetFriendRequests