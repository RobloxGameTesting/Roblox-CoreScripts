local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local Navigation = require(parent.Navigation)
local SocialStopwatch = require(parent.SocialStopwatch)

local AppPage = RobloxAppEnums.AppPage
local useNavigation = Navigation.useNavigation
local AddFriendsTile = require(script.Parent.AddFriendsTile)
local useSocialCarouselAnalytics = require(SocialCarousel.Analytics.useSocialCarouselAnalytics)
local useSocialCarouselContext = require(SocialCarousel.Contexts.useSocialCarouselContext)
local Constants = require(SocialCarousel.Common.Constants)
local useNewFriendRequestsCount = require(SocialCarousel.Hooks.useNewFriendRequestsCount)

local function AddFriendsTileContainer(props)
	local navigation = useNavigation()
	local socialCarouselAnalytics = useSocialCarouselAnalytics()
	local socialCarouselContext = useSocialCarouselContext()
	local badge = useNewFriendRequestsCount()
	local onActivated = React.useCallback(function()
		socialCarouselAnalytics.addFriendsPressed(props.index)
		SocialStopwatch.Stopwatch.start(SocialStopwatch.Events.AFPUserTileLoadFromHomeCarousel)
		navigation.navigate(AppPage.CoHubAddConnections)
	end, { navigation })

	React.useEffect(function()
		socialCarouselContext.onSuccessfulRender(Constants.ANALYTICS.UI_LOADING_EVENTS.ADD_FRIENDS)
	end, {})

	return React.createElement(
		AddFriendsTile,
		Cryo.Dictionary.join(props, {
			onActivated = onActivated,
			badge = badge,
		})
	)
end

return AddFriendsTileContainer