local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local NavigationRodux = require(parent.NavigationRodux)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local Navigation = require(parent.Navigation)

local AppPage = RobloxAppEnums.AppPage
local NavigateBack = NavigationRodux.Thunks.NavigateBack
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useNavigation = Navigation.useNavigation
local ShareQRTile = require(script.Parent.ShareQRTile)
local useSocialCarouselAnalytics = require(SocialCarousel.Analytics.useSocialCarouselAnalytics)
local useSocialCarouselContext = require(SocialCarousel.Contexts.useSocialCarouselContext)
local Constants = require(SocialCarousel.Common.Constants)

local FFlagSocialCarouselShareQRBackToAddFriends = require(parent.SharedFlags).FFlagSocialCarouselShareQRBackToAddFriends
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function ShareQRTileContainer(props)
	local navigation = useNavigation()
	local dispatch = useDispatch()
	local socialCarouselAnalytics = useSocialCarouselAnalytics()
	local socialCarouselContext = useSocialCarouselContext()

	local onActivated = React.useCallback(
		function()
			socialCarouselAnalytics.shareQRPressed(props.index)
			local onClose
			if FFlagSocialCarouselShareQRBackToAddFriends then
				onClose = function()
					if FFlagSignalsNavP3Dispatch then
						navigationCommands.back(true)
					else
						dispatch(NavigateBack(true))
					end
					navigation.navigate(AppPage.CoHubAddConnections)
				end
			end

			if socialCarouselContext.navigateToQRCodePage then
				socialCarouselContext.navigateToQRCodePage({
					source = Constants.ANALYTICS.SRC.HOMEPAGE_FRIENDS_CAROUSEL,
					onClose = onClose,
				})
			end
		end,
		{
			dispatch,
			navigation,
			props.index,
			socialCarouselAnalytics.shareQRPressed,
			socialCarouselContext.navigateToQRCodePage,
		}
	)

	React.useEffect(function()
		socialCarouselContext.onSuccessfulRender(Constants.ANALYTICS.UI_LOADING_EVENTS.SHARE_QR)
	end, {})

	return React.createElement(
		ShareQRTile,
		Cryo.Dictionary.join(props, { onActivated = onActivated })
	)
end

return ShareQRTileContainer