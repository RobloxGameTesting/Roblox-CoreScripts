local FriendRequests = script:FindFirstAncestor("FriendRequests")
local parent = FriendRequests.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)
local Following = require(parent.DataHydration.Following)
local FriendsRequests = require(parent.DataHydration.FriendsRequests)
local SharedFlags = require(parent.SharedFlags)
local UserList = require(parent.UserList)

local FFlagAddFriendsAcceptedRequestUx = SharedFlags.FFlagAddFriendsAcceptedRequestUx
local FFlagAddFriendsClassmateFriendRequestSource = SharedFlags.FFlagAddFriendsClassmateFriendRequestSource

local ContextInfoTypes = UserList.Enums.ContextInfoTypes
local FriendshipOriginSourceType = DataHydration.Friends.Enums.FriendshipOriginSourceType

local computed = Signals.createComputed(function()
	return nil
end)

local function useFollowState(id: string?): (boolean, boolean)
	local isFollowing = React.useMemo(function()
		return if id then Following.FollowingStore.get().GetIsFollowing(id) else nil
	end, { id })
	local isFollowed = React.useMemo(function()
		return if id then Following.FollowingStore.get().GetIsFollowed(id) else nil
	end, { id })
	local signalState = SignalsReact.useSignalState(if isFollowing then isFollowing.data else computed)
	local signalState2 = SignalsReact.useSignalState(if isFollowed then isFollowed.data else computed)
	return signalState == true, signalState2 == true
end

local function useSentFromExperienceName(sourceUniverseId: number?)
	local text = if sourceUniverseId and sourceUniverseId ~= 0 then tostring(sourceUniverseId) else nil
	local computed = React.useMemo(function()
		local fetchGameInfo = if text
			then DataHydration.Game.getGameInfoStore(false).getAndFetchGameInfo(text, function()
				return true
			end)
			else nil

		return Signals.createComputed(function(p)
			return if fetchGameInfo then fetchGameInfo.data(p) else nil
		end)
	end, { text })
	local signalState = SignalsReact.useSignalState(computed)
	if
		text
		and signalState
		and not signalState.isUnavailable
		and signalState.name ~= nil
		and signalState.name ~= ""
	then
		return signalState.name
	end
	return nil
end

local function useFriendRequestContextInfoSource(data, friendStatus)
	local flag = data ~= nil
	local contactName = if data then data.contactName else nil
	local originSourceType = if data then data.originSourceType else nil
	local len = if data and data.mutualFriendsIds then #data.mutualFriendsIds else 0
	local followState, v = useFollowState(if data then data.id else nil)
	local sentFromExperienceName = useSentFromExperienceName(if data then data.sourceUniverseId else nil)
	local isFriend = FFlagAddFriendsAcceptedRequestUx and friendStatus == Enum.FriendStatus.Friend

	return React.useMemo(
		function()
			if not flag then
				return nil
			end

			local kind
			if isFriend then
				kind = ContextInfoTypes.NewFriend
			elseif contactName and contactName ~= "" then
				kind = ContextInfoTypes.HaveContact
			elseif originSourceType == FriendshipOriginSourceType.PhoneContactImporter then
				kind = ContextInfoTypes.FromCI
			elseif originSourceType == FriendshipOriginSourceType.QrCode then
				kind = ContextInfoTypes.FromQR
			elseif
				FFlagAddFriendsClassmateFriendRequestSource
				and originSourceType == FriendshipOriginSourceType.SchoolMemberList
			then
				kind = ContextInfoTypes.SchoolMemberList
			elseif len > 0 then
				kind = ContextInfoTypes.MutualFriends
			elseif sentFromExperienceName ~= nil then
				kind = ContextInfoTypes.FromExperience
			elseif followState then
				kind = ContextInfoTypes.FollowingUser
			elseif v then
				kind = ContextInfoTypes.FollowingMe
			end

			return {
				type = kind,
				mutualFriendsCount = if kind == ContextInfoTypes.MutualFriends then len else nil,
				contactName = if kind == ContextInfoTypes.HaveContact then contactName else nil,
				sentFromExperienceName = if kind == ContextInfoTypes.FromExperience then sentFromExperienceName else nil,
			}
		end,
		{
			flag,
			contactName,
			originSourceType,
			len,
			sentFromExperienceName,
			followState,
			v,
			isFriend,
		}
	)
end

return useFriendRequestContextInfoSource