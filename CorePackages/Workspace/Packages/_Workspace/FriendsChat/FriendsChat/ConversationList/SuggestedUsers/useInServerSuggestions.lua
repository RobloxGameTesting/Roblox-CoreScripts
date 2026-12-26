local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local GetInServerPlayersStore = require(FriendsChat.Stores.GetInServerPlayersStore)
local SuggestedUserTypes = require(script.Parent.SuggestedUserTypes)

local DataStatus = DataHydration.DataStatus

local set = {
	[Enum.FriendStatus.NotFriend] = true,
	[Enum.FriendStatus.FriendRequestSent] = true,
	[Enum.FriendStatus.FriendRequestReceived] = true,
}

local function isSameEligibility(a, b): boolean
	if a.isPending ~= b.isPending or a.isEnabled ~= b.isEnabled or #a.userIds ~= #b.userIds then
		return false
	end
	for k, userId in a.userIds do
		if b.userIds[k] ~= userId then
			return false
		end
	end
	return true
end

local function useInServerSuggestions(list, isEnabled: boolean)
	local computed = React.useMemo(function()
		local friendsStore = DataHydration.Friends.FriendsStore.get()
		local set2 = {}
		for _, item in list do
			set2[item] = true
		end

		return Signals.createComputed(function(p)
			if not isEnabled then
				return { userIds = {}, isPending = false, isEnabled = false }
			end
			local userIds = {}
			local isPending = false
			local count = 0
			for _, userId in GetInServerPlayersStore(false).getUserIds(p) do
				if count >= 25 then
					break
				end
				if not set2[userId] then
					count += 1
					local friendshipStatus = friendsStore.GetFriendshipStatus(userId)
					local data = friendshipStatus.data(p)
					if data == nil then
						isPending = isPending or friendshipStatus.status(p) == DataStatus.NotReady
					elseif set[data] then
						table.insert(userIds, userId)
					end
				end
			end
			return { userIds = userIds, isPending = isPending, isEnabled = true }
		end, isSameEligibility)
	end, { table.concat(list, ","), isEnabled })
	local signalState = SignalsReact.useSignalState(computed)

	local ref = React.useRef(false)
	local isPending = not ref.current and (signalState.isPending or signalState.isEnabled ~= isEnabled)
	React.useLayoutEffect(function()
		if not isPending and isEnabled then
			ref.current = true
		end
	end, { isPending, isEnabled })

	return React.useMemo(function()
		return {
			userIds = signalState.userIds,
			isLoading = isPending,
		}
	end, { signalState, isPending })
end

return useInServerSuggestions