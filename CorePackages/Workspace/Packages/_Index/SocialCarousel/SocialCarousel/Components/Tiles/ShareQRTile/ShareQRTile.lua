local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local Localization = require(parent.Localization)
local FFlagSocialCarouselXXSmallTiles = require(SocialCarousel.Flags.FFlagSocialCarouselXXSmallTiles)

local useLocalization = Localization.Hooks.useLocalization
local Constants = require(SocialCarousel.Common.Constants)
local Tile = require(SocialCarousel.BaseComponents.Tile)

local function ShareQRTile(props)
	local isCompact = FFlagSocialCarouselXXSmallTiles and props.isCompact == true
	local localization = useLocalization({
		shareQRHeading = Constants.LOCALIZATION.SHARE_QR_HEADING,
	})

	return React.createElement(Tile, {
		testId = props.testId or `--social-social-carousel-view-share-qr-{props.index}`,
		index = props.index,
		itemSize = props.itemSize,
		onActivated = props.onActivated,
		title = localization.shareQRHeading,
		icon = isCompact and "squares-grid-qr" or "icons/actions/friend_sort/qr_code",
		iconScale = if isCompact then Constants.TILE_ICON_SCALE else nil,
		selectionOrder = props.selectionOrder,
	})
end

return ShareQRTile