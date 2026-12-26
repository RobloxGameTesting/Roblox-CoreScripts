local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local DataHydration = require(parent.DataHydration)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useTokens = Foundation.Hooks.useTokens

local GameTileConstants = require(GameTile.GameTileConstants)
local resolveIarcRatingIcon = require(GameTile.Overlays.resolveIarcRatingIcon)

local function GameTileIarcRatingIcon(props)
	local tokens = useTokens()
	local iarcRatingIcon = resolveIarcRatingIcon(props.gameInfo, props.preferMinimized)
	if not iarcRatingIcon then
		return nil
	end

	local iconHeight = if iarcRatingIcon.isMinimized then props.minimizedIconHeight else props.fullIconHeight
	local position, anchorPoint = GameTileConstants.TileBadgePositionCalculators.ImageBottomRight(tokens.Padding.Medium)

	return React.createElement(Foundation.Image, {
		Image = iarcRatingIcon.contentId,
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromOffset(math.round(iconHeight * iarcRatingIcon.aspectRatio), math.round(iconHeight)),
		Position = position,
		AnchorPoint = anchorPoint,
		testId = "game-tile-iarc-rating-icon",
	})
end

return React.memo(GameTileIarcRatingIcon)