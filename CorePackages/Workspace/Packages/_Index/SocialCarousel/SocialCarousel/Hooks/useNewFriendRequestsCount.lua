local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent

local React = require(parent.React)
local RoactAppExperiment = require(parent.RoactAppExperiment)
local useSignalState = require(parent.SignalsReact).useSignalState
local FriendsRequests = require(parent.DataHydration.FriendsRequests)
local UnseenRequestsStore = FriendsRequests.UnseenRequestsStore
local FStringNewFriendRequestsBadgeLayer = require(parent.SharedFlags).FStringNewFriendRequestsBadgeLayer

local FFlagSocialCarouselEnableNewFriendRequestsBadgeForAll = require(SocialCarousel.Flags.FFlagSocialCarouselEnableNewFriendRequestsBadgeForAll)

local function useNewFriendRequestsCount(): string?
	local userExperiment = if FFlagSocialCarouselEnableNewFriendRequestsBadgeForAll
		then true
		else RoactAppExperiment.useUserExperiment(
			{ FStringNewFriendRequestsBadgeLayer },
			function(fStringNewFriendRequestsBadgeLayers)
				local fStringNewFriendRequestsBadgeLayer = fStringNewFriendRequestsBadgeLayers[FStringNewFriendRequestsBadgeLayer]
					or {}
				return fStringNewFriendRequestsBadgeLayer.showNewFriendRequestsBadge
			end
		)

	local unseenRequestCount = React.useMemo(function()
		return UnseenRequestsStore.get().getUnseenRequestCount()
	end, {})

	local signalState = useSignalState(unseenRequestCount.data) or 0

	local flag = signalState > 0

	local text = tostring(signalState)

	return if userExperiment and flag then text else nil
end

return useNewFriendRequestsCount