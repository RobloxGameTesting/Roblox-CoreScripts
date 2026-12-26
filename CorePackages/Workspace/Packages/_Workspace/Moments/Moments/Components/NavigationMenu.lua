local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local FFlagMomentsFollowingFeed = require(Moments.Flags.FFlagMomentsFollowingFeed)
local useTrendingFeedLabel = require(Moments.Hooks.useTrendingFeedLabel)

local ThreeDotsHorizontal = BuilderIcons.Icon.ThreeDotsHorizontal

local IconButton = Foundation.IconButton
local Menu = Foundation.Menu

local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local useLocalization = Localization.Hooks.useLocalization
local useToggleState = MomentsCommon.Hooks.useToggleState

local options = {
	trending = "Feature.Moments.Label.FeedTrending",
	myMoments = "Feature.Moments.Label.FeedMyMoments",
}

local function NavigationMenu(props)
	local localization = useLocalization(options)
	local text = localization.trending
	if FFlagMomentsFollowingFeed then
		text = useTrendingFeedLabel()
	end
	local toggleState = useToggleState()

	local onActivated = React.useCallback(function()
		if toggleState.enabled then
			toggleState.disable()
		else
			toggleState.enable()
		end
	end, { toggleState.enabled, toggleState.enable, toggleState.disable })

	local onActivated2 = React.useCallback(function()
		toggleState.disable()
		props.onNavigateToTrending()
	end, { toggleState.disable, props.onNavigateToTrending })

	local onActivated3 = React.useCallback(function()
		toggleState.disable()
		props.onNavigateToMyMoments()
	end, { toggleState.disable, props.onNavigateToMyMoments })

	local items = React.useMemo(function()
		return {
			{
				id = "trending",
				text = text,
				onActivated = onActivated2,
			},
			{
				id = "myMoments",
				text = localization.myMoments,
				onActivated = onActivated3,
			},
		}
	end, { onActivated2, onActivated3, localization, text })

	local moreMenuButton = React.createElement(IconButton, {
		LayoutOrder = props.layoutOrder,
		icon = ThreeDotsHorizontal,
		onActivated = onActivated,
		variant = props.buttonVariant or ButtonVariant.OverMedia,
		size = InputSize.Medium,
		isCircular = true,
		Selectable = true,
		testId = props.buttonTestId or "--moments-navigation-menu-button",
	})

	return React.createElement(Menu, {
		align = Foundation.Enums.PopoverAlign.End,
		isOpen = toggleState.enabled,
		items = items,
		LayoutOrder = props.layoutOrder,
		onPressedOutside = toggleState.disable,
		side = Foundation.Enums.PopoverSide.Bottom,
	}, { MoreMenuButton = moreMenuButton })
end

return NavigationMenu