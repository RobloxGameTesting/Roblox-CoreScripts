local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local useFeed = require(Moments.Components.Feed.FeedContext).useFeed
local MomentOverlayInsetContext = require(Moments.Components.Feed.Items.Moment.MomentOverlayInsetContext)
local MomentUnavailableView = require(script.Parent.MomentUnavailableView)
local useIsPagerItemActive = require(Moments.Components.VerticalPager).useIsPagerItemActive
local FFlagMomentsFeedAboveNavBar = require(Moments.Flags.FFlagMomentsFeedAboveNavBar)
local FFlagMomentsHideNavBarOnScroll = require(Moments.Flags.FFlagMomentsHideNavBarOnScroll)

local usePreferences = Foundation.Hooks.usePreferences

local function MomentUnavailableItem(props)
	local feed = useFeed()
	local reducedMotion = usePreferences().reducedMotion
	local momentOverlayInset = MomentOverlayInsetContext.useMomentOverlayInset()

	local bottomInsetRatio
	if FFlagMomentsHideNavBarOnScroll then
		bottomInsetRatio = MomentOverlayInsetContext.useMomentOverlayInsetRatio()
	end

	local bottomInset = if FFlagMomentsFeedAboveNavBar then 0 else momentOverlayInset

	if bottomInsetRatio ~= nil then
		bottomInset = momentOverlayInset
	end
	local isPagerItemActive = useIsPagerItemActive()

	local scrollToNext = feed.scrollToNext
	local onNext = React.useCallback(function()
		if scrollToNext ~= nil then
			scrollToNext()
		end
	end, { scrollToNext })

	return React.createElement(MomentUnavailableView, {
		LayoutOrder = props.LayoutOrder,
		isModerated = props.isModerated,
		onNext = onNext,
		animate = feed.isActiveFeed and feed.isPlaybackActive and isPagerItemActive and not reducedMotion,
		bottomInset = bottomInset,
		bottomInsetRatio = bottomInsetRatio,
	})
end

return MomentUnavailableItem