local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local Navigation = require(parent.Navigation)
local RoactAppExperiment = require(parent.RoactAppExperiment)
local useSignalState = require(parent.SignalsReact).useSignalState
local FriendsRequests = require(parent.DataHydration.FriendsRequests)
local UnseenRequestsStore = FriendsRequests.UnseenRequestsStore

local useNavigationFocus = Navigation.useNavigationFocus
local useSocialCarouselAnalytics = require(SocialCarousel.Analytics.useSocialCarouselAnalytics)
local getBadgeAnalyticsFields = require(SocialCarousel.Analytics.getBadgeAnalyticsFields)
local FStringNewFriendRequestsBadgeLayer = require(parent.SharedFlags).FStringNewFriendRequestsBadgeLayer

local FFlagSocialCarouselEnableNewFriendRequestsBadgeForAll = require(SocialCarousel.Flags.FFlagSocialCarouselEnableNewFriendRequestsBadgeForAll)

local function useAddFriendsTileSeenImpression(absolutePosition: number?)
	local socialCarouselAnalytics = useSocialCarouselAnalytics()
	local addFriendsTileSeen = socialCarouselAnalytics.addFriendsTileSeen
	local navigationFocus = useNavigationFocus()
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local userExperiment = if FFlagSocialCarouselEnableNewFriendRequestsBadgeForAll
		then true
		else RoactAppExperiment.useUserExperiment(
			{ FStringNewFriendRequestsBadgeLayer },
			function(fStringNewFriendRequestsBadgeLayers): boolean
				local fStringNewFriendRequestsBadgeLayer = fStringNewFriendRequestsBadgeLayers[FStringNewFriendRequestsBadgeLayer]
					or {}
				return fStringNewFriendRequestsBadgeLayer.showNewFriendRequestsBadge == true
			end
		)

	local unseenRequestCount = React.useMemo(function()
		return UnseenRequestsStore.get().getUnseenRequestCount()
	end, {})

	local signalState = useSignalState(unseenRequestCount.data)
	local isReady = useSignalState(unseenRequestCount.status) == "Ready"

	local current = signalState or 0

	React.useEffect(
		function()
			if not isReady or absolutePosition == nil then
				return
			end

			local badgeAnalyticsFields = getBadgeAnalyticsFields(current, userExperiment)
			local refCurrent = ref.current
			if refCurrent == current and ref2.current == badgeAnalyticsFields.badgeShown then
				return
			end
			if not navigationFocus then
				return
			end

			if not addFriendsTileSeen then
				return
			end

			addFriendsTileSeen({
				newRequestCount = badgeAnalyticsFields.newRequestCount,
				previousCount = refCurrent,
				trigger = refCurrent == nil and "initial" or "valueChanged",
				badgeEnabled = badgeAnalyticsFields.badgeEnabled,
				badgeShown = badgeAnalyticsFields.badgeShown,
				badgeCapped = badgeAnalyticsFields.badgeCapped,
				absolutePosition = absolutePosition,
			})
			ref.current = current
			ref2.current = badgeAnalyticsFields.badgeShown
		end,
		{
			absolutePosition,
			navigationFocus,
			current,
			userExperiment,
			isReady,
			addFriendsTileSeen,
		}
	)
end

return useAddFriendsTileSeenImpression