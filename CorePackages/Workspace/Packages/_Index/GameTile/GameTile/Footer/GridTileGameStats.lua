local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local React = require(parent.React)
local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local UIBlox = require(parent.UIBlox)

local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local getGameTileMetadataFont = require(GameTile.Footer.getGameTileMetadataFont)
local useTextSizeOffset = UIBlox.Core.Style.useTextSizeOffset
local Responsive = require(parent.Responsive)
local useBreakpointXOrSmaller = Responsive.useBreakpointXOrSmaller
local GameTileTypes = require(GameTile.GameTileTypes)

local FFlagLuaAppFixSmallScreenFooterStatsOverlap = require(parent.SharedFlags).FFlagLuaAppFixSmallScreenFooterStatsOverlap
local FFlagLuaAppNarrowTileHideRating = require(parent.SharedFlags).FFlagLuaAppNarrowTileHideRating
local FFlagLuaAppNarrowTileHidePlayerCount = require(parent.SharedFlags).FFlagLuaAppNarrowTileHidePlayerCount

local iconsstatusgamesrating_small = Images["icons/status/games/rating_small"]
local iconsstatusgamespeopleplaying_small = Images["icons/status/games/people-playing_small"]

local vector2 = Vector2.new(math.huge, math.huge)

local function GridTileGameStats(props)
	local designTokens = useDesignTokens()
	local textSizeOffset = useTextSizeOffset()
	local tokens = useTokens()

	local isNarrow
	if FFlagLuaAppFixSmallScreenFooterStatsOverlap then
		isNarrow = useBreakpointXOrSmaller(Responsive.Keys.XSmall)
			and props.gameTileLayoutType == GameTileTypes.GameTileLayoutType.Narrow
	else
		isNarrow = false
	end

	local isNarrow2 = useBreakpointXOrSmaller(Responsive.Keys.Small)
		and props.gameTileLayoutType == GameTileTypes.GameTileLayoutType.Narrow

	local v = isNarrow or props.compactMetadataFormat

	local size_500 = if props.isUnifiedGameTile then tokens.Size.Size_500 else designTokens.Size.Size_500
	local v2
	if props.isUnifiedGameTile then
		v2 = if v then tokens.Gap.XXSmall else tokens.Gap.XSmall
	else
		v2 = designTokens.Size.Size_100
	end
	local offset
	if props.isUnifiedGameTile then
		offset = if isNarrow then tokens.Gap.XXSmall else tokens.Gap.Small
	else
		offset = designTokens.Size.Size_200
	end
	local default
	if props.isUnifiedGameTile then
		default = tokens.Color.Content.Default
	else
		default = designTokens.Color.Content.Default
	end
	local gameTileMetadataFont = getGameTileMetadataFont(
		props.useLargerFont,
		designTokens,
		tokens or nil,
		if props.isUnifiedGameTile then true else nil,
		props.compactMetadataFormat
	)
	local fontSize = gameTileMetadataFont.FontSize
	local font = gameTileMetadataFont.Font

	local v3 = textSizeOffset > 0 and isNarrow2

	local scaledFontSize = fontSize / 1.26

	local ratingText = props.ratingText
	local result = React.useMemo(
		function()
			if FFlagLuaAppNarrowTileHideRating and props.hideRating or ratingText == nil or ratingText == "" then
				return 0
			end
			return Style.GetTextSize(ratingText, fontSize, font, vector2, {
				addTemporaryPadding = false,
			}).X
		end,
		{
			ratingText,
			fontSize,
			font,
			textSizeOffset,
			if FFlagLuaAppNarrowTileHideRating then props.hideRating else nil,
		}
	)
	local sum = scaledFontSize + v2 + result + offset

	return React.createElement("Frame", {
		Size = UDim2.new(
			1,
			0,
			if v3 then 1 else 0,
			if v3 then 0 else size_500 + textSizeOffset
		),
		Position = props.Position,
		ClipsDescendants = false,
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = if v3 then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = if v3 then nil else UDim.new(0, offset),
		}),
		RatingsFrame = if FFlagLuaAppNarrowTileHideRating and props.hideRating
			then nil
			else React.createElement("Frame", {
				Size = UDim2.new(
					0,
					result + scaledFontSize + v2,
					0,
					size_500 + textSizeOffset
				),
				LayoutOrder = 1,
				BackgroundTransparency = 1,
			}, {
				RatingIconSlot = React.createElement("Frame", {
					LayoutOrder = 1,
					Size = UDim2.fromOffset(scaledFontSize, scaledFontSize),
					ClipsDescendants = false,
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0, 0.5),
					AnchorPoint = Vector2.new(0, 0.5),
				}, {
					Icon = React.createElement(ImageSetLabel, {
						Image = iconsstatusgamesrating_small,
						ImageColor3 = default.Color3,
						ImageTransparency = 0,
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(scaledFontSize, scaledFontSize),
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
					}),
				}),
				RatingText = React.createElement("TextLabel", {
					LayoutOrder = 2,
					Text = ratingText,
					Size = UDim2.new(
						0,
						result + v2,
						0,
						fontSize + textSizeOffset
					),
					Position = UDim2.new(0, scaledFontSize + v2, 0.5, 0),
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					TextSize = fontSize,
					FontFace = normalizeFontFace(gameTileMetadataFont.Font),
					TextTransparency = default.Transparency,
					TextColor3 = default.Color3,
					TextWrapped = false,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
				}),
			}),
		PlayerCountFrame = if FFlagLuaAppNarrowTileHidePlayerCount and props.hidePlayerCount
			then nil
			else React.createElement("Frame", {
				Size = if v3 then UDim2.new(1, 0, 0, size_500 + textSizeOffset)
					elseif FFlagLuaAppNarrowTileHideRating and props.hideRating
					then UDim2.new(1, 0, 0, size_500 + textSizeOffset)
					else UDim2.new(1, -sum, 0, size_500 + textSizeOffset),
				LayoutOrder = 2,
				BackgroundTransparency = 1,
			}, {
				PlayerCountIconSlot = React.createElement("Frame", {
					Position = UDim2.new(0, 0, 0.5, 0),
					LayoutOrder = 1,
					Size = UDim2.fromOffset(scaledFontSize, scaledFontSize),
					ClipsDescendants = false,
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0, 0.5),
				}, {
					Icon = React.createElement(ImageSetLabel, {
						Image = iconsstatusgamespeopleplaying_small,
						ImageColor3 = default.Color3,
						ImageTransparency = 0,
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(scaledFontSize, scaledFontSize),
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
					}),
				}),
				PlayerCountText = React.createElement("TextLabel", {
					LayoutOrder = 2,
					Text = props.playerCountText,
					Size = UDim2.new(
						1,
						-scaledFontSize - v2,
						0,
						fontSize + textSizeOffset
					),
					Position = UDim2.new(0, scaledFontSize + v2, 0.5, 0),
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					TextSize = gameTileMetadataFont.FontSize,
					FontFace = normalizeFontFace(gameTileMetadataFont.Font),
					TextTransparency = default.Transparency,
					TextColor3 = default.Color3,
					TextWrapped = false,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
				}),
			}),
	})
end

return GridTileGameStats