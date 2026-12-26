local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local Localization = require(parent.Localization)
local FFlagSocialCarouselXXSmallTiles = require(SocialCarousel.Flags.FFlagSocialCarouselXXSmallTiles)

local useLocalization = Localization.Hooks.useLocalization
local Constants = require(SocialCarousel.Common.Constants)
local Tile = require(SocialCarousel.BaseComponents.Tile)

local function AddFriendsTile(props)
	local isCompact = FFlagSocialCarouselXXSmallTiles and props.isCompact == true
	local localization = useLocalization({
		addFriendsHeading = if isCompact
			then Constants.LOCALIZATION.ADD_FRIENDS_HEADING_SENTENCE_CASE
			else Constants.LOCALIZATION.ADD_FRIENDS_HEADING,
	})

	return React.createElement(Tile, {
		testId = props.testId or `--social-social-carousel-view-add-friends-{props.index}`,
		index = props.index,
		itemSize = props.itemSize,
		onActivated = props.onActivated,
		title = localization.addFriendsHeading,
		icon = isCompact and "person-plus" or "icons/actions/friend_sort/add_friends",
		iconScale = if isCompact then Constants.TILE_ICON_SCALE else nil,
		titleOverhang = if isCompact then Constants.ADD_FRIENDS_TITLE_OVERHANG else nil,
		selectionOrder = props.selectionOrder,
		badge = props.badge,
	})
end

return AddFriendsTile