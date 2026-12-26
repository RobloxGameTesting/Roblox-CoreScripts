local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local Enums = require(SocialCarousel.Common.Enums)
local Tile = Enums.Tile
local UserTile = require(SocialCarousel.Components.Tiles.UserTile)
local AddFriendsTile = require(SocialCarousel.Components.Tiles.AddFriendsTile)
local FriendsHintTile = require(SocialCarousel.Components.Tiles.FriendsHintTile)
local StartSquadTile = require(SocialCarousel.Components.Tiles.StartSquadTile)
local ShareQRTile = require(SocialCarousel.Components.Tiles.ShareQRTile)
local BaseComponentsTile = require(SocialCarousel.BaseComponents.Tile)
local FFlagSocialCarouselShareQREnabled = require(parent.SharedFlags).FFlagSocialCarouselShareQREnabled
local FFlagSocialCarouselInGameTitleMarquee = require(parent.SharedFlags).FFlagSocialCarouselInGameTitleMarquee
local FFlagSocialCarouselXXSmallTiles = require(SocialCarousel.Flags.FFlagSocialCarouselXXSmallTiles)

local function renderUserTile(
	item,
	index: number,
	itemSize: UDim2,
	selectionOrder: number?,
	onTileContentChanged,
	_: boolean?,
	playStatus,
	onMarqueeFinished,
	marqueeRunId: number?,
	onManualMarqueeStart,
	onManualMarqueeEnd,
	marqueeOnFocusEnabled: boolean?,
	marqueeShortTitlesEnabled: boolean?
)
	local props = {
		item = item,
		index = index,
		itemSize = itemSize,
		selectionOrder = selectionOrder,
		onTileContentChanged = onTileContentChanged,
	}
	if FFlagSocialCarouselInGameTitleMarquee then
		props.playStatus = playStatus
		props.onMarqueeFinished = onMarqueeFinished
		props.marqueeRunId = marqueeRunId
		props.onManualMarqueeStart = onManualMarqueeStart
		props.onManualMarqueeEnd = onManualMarqueeEnd
		props.marqueeOnFocusEnabled = marqueeOnFocusEnabled
		props.marqueeShortTitlesEnabled = marqueeShortTitlesEnabled
	end
	return React.createElement(UserTile, props)
end

return {
	[Tile.Friend] = renderUserTile,
	[Tile.Recommendation] = renderUserTile,
	[Tile.FriendRequest] = renderUserTile,
	[Tile.AddFriends] = function(_, index: number, itemSize: UDim2, selectionOrder: number?, _, flag: boolean?)
		return React.createElement(AddFriendsTile, {
			index = index,
			itemSize = itemSize,
			selectionOrder = selectionOrder,
			isCompact = if FFlagSocialCarouselXXSmallTiles then flag else nil,
		})
	end,
	[Tile.FriendsHint] = function(_, index: number, itemSize: UDim2, selectionOrder: number?, _)
		return React.createElement(FriendsHintTile, {
			index = index,
			itemSize = itemSize,
			selectionOrder = selectionOrder,
		})
	end,
	[Tile.StartSquad] = function(item, index: number, itemSize: UDim2, selectionOrder: number?, _, flag: boolean?)
		return React.createElement(StartSquadTile, {
			index = index,
			item = item,
			itemSize = itemSize,
			selectionOrder = selectionOrder,
			isCompact = if FFlagSocialCarouselXXSmallTiles then flag else nil,
		})
	end,
	[Tile.ShareQR] = if FFlagSocialCarouselShareQREnabled
		then function(_, index: number, itemSize: UDim2, selectionOrder: number?, _, flag: boolean?)
			return React.createElement(ShareQRTile, {
				index = index,
				itemSize = itemSize,
				selectionOrder = selectionOrder,
				isCompact = if FFlagSocialCarouselXXSmallTiles then flag else nil,
			})
		end
		else nil,

	[Tile.Skeleton] = function(_, index: number, itemSize: UDim2, _: number?, _)
		return React.createElement(BaseComponentsTile, {
			isLoading = true,
			index = index,
			itemSize = itemSize,
		})
	end,
}