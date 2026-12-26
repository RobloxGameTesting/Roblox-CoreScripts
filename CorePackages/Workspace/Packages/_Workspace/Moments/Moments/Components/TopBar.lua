local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local FFlagMomentsSearchInterface = require(Moments.Flags.FFlagMomentsSearchInterface)

local Localization = require(parent.Localization)
local React = require(parent.React)
local MomentsFeedType = require(Moments.Enums.MomentsFeedType)
local MomentsHeaderContainer = require(Moments.Components.MomentsHeader.MomentsHeaderContainer)
local FFlagMomentsCreateAvatarPosts = require(parent.SharedFlags).FFlagMomentsCreateAvatarPosts

local useLocalization = Localization.Hooks.useLocalization

local v = { defaultTitle = "Feature.Moments.Label.MomentsExperienceName" }

local function TopBar(props)
	local localization = useLocalization(v)

	return React.createElement(MomentsHeaderContainer, {
		layoutOrder = props.layoutOrder,
		variant = props.isBaseScreen and "base" or "close",
		showFtuxTooltip = props.showFtuxTooltip,
		onFtuxTooltipDismissed = props.onFtuxTooltipDismissed,
		onCreatePressed = props.onCreatePressed,
		onCreateAvatarMomentPressed = if FFlagMomentsCreateAvatarPosts then props.onCreateAvatarMomentPressed else nil,

		onClose = props.onClose,
		onNavigateToTrending = props.onNavigateToTrending,
		onSearch = if FFlagMomentsSearchInterface then props.onSearch else nil,
		onNavigateToMyMoments = props.onNavigateToMyMoments,
		title = props.title or localization.defaultTitle,
		showTopScrim = props.showTopScrim,
		animateWithImmersiveChrome = true,
		showHamburger = props.showHamburger,
		selectedFeedType = props.selectedFeedType,
		onFeedTypeSelected = props.onFeedTypeSelected,
	})
end

return TopBar