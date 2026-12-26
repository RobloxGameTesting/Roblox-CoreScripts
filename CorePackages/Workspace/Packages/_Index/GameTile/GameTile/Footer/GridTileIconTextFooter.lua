local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local React = require(parent.React)
local useDesignTokens = require(parent.Style).useDesignTokens
local UIBlox = require(parent.UIBlox)

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local getGameTileMetadataFont = require(GameTile.Footer.getGameTileMetadataFont)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useTextSizeOffset = UIBlox.Core.Style.useTextSizeOffset
local GameTileTypes = require(GameTile.GameTileTypes)

local function GridTileIconTextFooter(props)
	local designTokens = useDesignTokens()
	local textSizeOffset = useTextSizeOffset()
	local tokens = useTokens()
	local size_500 = if props.isUnifiedGameTile then tokens.Size.Size_500 else designTokens.Size.Size_500
	local v
	if props.isUnifiedGameTile then
		v = if props.isNarrowScreenXSmall and props.gameTileLayoutType == GameTileTypes.GameTileLayoutType.Narrow
			then tokens.Gap.XXSmall
			else tokens.Gap.XSmall
	else
		v = designTokens.Size.Size_100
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
		if props.isUnifiedGameTile then true else nil
	)

	local fontSize = gameTileMetadataFont.FontSize
	local v2, v3

	if props.iconSize then
		v3 = props.iconSize
		v2 = designTokens.Size.Size_500
	else
		v3 = fontSize / 1.26
		v2 = v3
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, size_500 + textSizeOffset),
		AutomaticSize = Enum.AutomaticSize.None,
		Position = props.Position,
		ClipsDescendants = false,
		BackgroundTransparency = 1,
	}, {
		IconSlot = React.createElement("Frame", {
			LayoutOrder = 1,
			Size = UDim2.fromOffset(v2, v2),
			ClipsDescendants = false,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0, 0.5),
			AnchorPoint = Vector2.new(0, 0.5),
		}, {
			Icon = if props.iconElement
				then props.iconElement
				else React.createElement(ImageSetLabel, {
					Image = props.icon,
					ImageColor3 = default.Color3,
					ImageTransparency = 0,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(v3, v3),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
				}),
		}),
		Text = React.createElement("TextLabel", {
			LayoutOrder = 2,
			Text = props.text,
			Size = UDim2.new(1, -(v2 + v), 0, fontSize + textSizeOffset),
			AutomaticSize = Enum.AutomaticSize.None,
			Position = UDim2.new(0, v2 + v, 0.5, 0),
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
	})
end

return GridTileIconTextFooter