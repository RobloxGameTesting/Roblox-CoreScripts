local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local Localization = require(parent.Localization)
local useNavigation = require(parent.Navigation).useNavigation

local React = require(parent.React)

local useSocialCarouselAnalytics = require(SocialCarousel.Analytics.useSocialCarouselAnalytics)
local useSocialCarouselContext = require(SocialCarousel.Contexts.useSocialCarouselContext)
local Tile = require(SocialCarousel.BaseComponents.Tile)
local FFlagSocialCarouselXXSmallTiles = require(SocialCarousel.Flags.FFlagSocialCarouselXXSmallTiles)

local useLocalization = Localization.Hooks.useLocalization

local Constants = require(SocialCarousel.Common.Constants)

local function StartSquadTile(props)
	local isCompact = FFlagSocialCarouselXXSmallTiles and props.isCompact == true
	local navigation = useNavigation()
	local socialCarouselAnalytics = useSocialCarouselAnalytics()
	local socialCarouselContext = useSocialCarouselContext()

	local localization = useLocalization({ startPartyText = Constants.LOCALIZATION.START_SQUAD_TEXT })

	local onActivated = React.useCallback(
		function()
			if props.item and props.item.onActivated then
				props.item.onActivated()
			else
				navigation.navigate(AppPage.Chat)
			end

			socialCarouselAnalytics.startSquadPressed(props.index)
		end,
		{
			navigation,
			props.item,
			props.index,
			socialCarouselAnalytics.startSquadPressed,
		}
	)

	React.useEffect(function()
		socialCarouselContext.onSuccessfulRender(Constants.ANALYTICS.UI_LOADING_EVENTS.START_SQUAD)
	end, {})

	return React.createElement(Tile, {
		testId = props.testId or `--social-social-carousel-view-start-squad-{props.index}`,
		index = props.index,
		itemSize = props.itemSize,
		onActivated = onActivated,
		title = localization.startPartyText,
		icon = isCompact and "person-play" or "icons/actions/friends/friendsplaying",
		iconScale = if isCompact then Constants.TILE_ICON_SCALE else nil,
		selectionOrder = props.selectionOrder,
	})
end

return StartSquadTile