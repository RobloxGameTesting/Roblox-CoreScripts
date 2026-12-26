local GameTile = script:FindFirstAncestor("GameTile")
local GridTileIconTextFooter = require(GameTile.Footer.GridTileIconTextFooter)
local GridTileTextFooter = require(GameTile.Footer.GridTileTextFooter)

local parent = GameTile.Parent
local React = require(parent.React)
local SponsoredTooltipHover = require(parent.Ads).SponsoredTooltipHover
local useLocalization = require(parent.Localization).Hooks.useLocalization
local UIBlox = require(parent.UIBlox)
local TooltipOrientation = UIBlox.App.Dialog.Enum.TooltipOrientation
local GameTileTypes = require(GameTile.GameTileTypes)
local getUserInputIsSelectionOnly = require(GameTile.Footer.getUserInputIsSelectionOnly)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Responsive = require(parent.Responsive)
local useBreakpointXOrLarger = Responsive.useBreakpointXOrLarger

function GridTileSponsoredFooter(props)
	local localization = useLocalization({
		sponsoredText = "Feature.GamePage.Label.Sponsored",
		adText = "Feature.GamePage.Label.Ad",
	})

	local v = if props.useLargerFont then 24 else 20
	local breakpointXOrLarger = useBreakpointXOrLarger(Responsive.Keys.Medium)

	if props.enableSponsoredFeedback then
		local content = React.createElement(GridTileTextFooter, {
			text = localization.adText,
			useLargerFont = props.useLargerFont,
			isUnifiedGameTile = props.isUnifiedGameTile,
			shouldSizeToContentWidth = true,
		})
		if breakpointXOrLarger and props.isSponsoredRatingFooterAllowed and props.gameStatsElement then
			return React.createElement(
				View,
				{ tag = "size-full-0 auto-y row align-y-center gap-xsmall clip" },
				{
					AdLabelWrapper = React.createElement(View, {
						LayoutOrder = 1,
						Size = UDim2.new(0, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.XY,
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						BackgroundTransparency = 1,
					}, { Content = content }),
					DotSeparator = React.createElement(GridTileTextFooter, {
						LayoutOrder = 2,
						text = "•",
						useLargerFont = props.useLargerFont,
						isUnifiedGameTile = props.isUnifiedGameTile,
						shouldSizeToContentWidth = true,
					}),
					GameStatsWrapper = React.createElement(View, {
						LayoutOrder = 3,
						Size = UDim2.new(0, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.XY,
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						BackgroundTransparency = 1,
					}, { Content = props.gameStatsElement }),
				}
			)
		end

		return content
	end

	return React.createElement(GridTileIconTextFooter, {
		iconElement = React.createElement(SponsoredTooltipHover, {
			tooltipOrientation = TooltipOrientation.Bottom,
			onActivateTooltip = props.onActivateSponsoredTooltip,
			size = UDim2.fromOffset(v, v),

			position = UDim2.fromScale(0.5, 0.5),
			anchorPoint = Vector2.new(0.5, 0.5),
			selectable = getUserInputIsSelectionOnly(),
			supportTenFootUi = true,
		}),
		text = localization.sponsoredText,

		iconSize = if props.useLargerFont then 24 else 20,
		useLargerFont = props.useLargerFont,
		isUnifiedGameTile = props.isUnifiedGameTile,
		gameTileLayoutType = props.gameTileLayoutType,
		isNarrowScreenXSmall = props.isNarrowScreenXSmall,
	})
end
return GridTileSponsoredFooter