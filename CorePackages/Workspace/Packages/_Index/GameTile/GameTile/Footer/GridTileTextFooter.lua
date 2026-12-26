local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local React = require(parent.React)

local useDesignTokens = require(parent.Style).useDesignTokens
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useTextSizeOffset = require(parent.UIBlox).Core.Style.useTextSizeOffset

local getGameTileMetadataFont = require(GameTile.Footer.getGameTileMetadataFont)

local function fn(p: number, linesOfText: number?): number -- 2 equivalent calls inferred from this helper
	return p * (linesOfText or 1)
end

local function GridTileTextFooter(props)
	local designTokens = useDesignTokens()
	local textSizeOffset = useTextSizeOffset()
	local tokens = useTokens()
	local size_500 = if props.isUnifiedGameTile then tokens.Size.Size_500 else designTokens.Size.Size_500
	local default
	if props.isUnifiedGameTile then
		default = tokens.Color.Content.Default
	else
		default = designTokens.Color.Content.Default
	end
	local gameTileMetadataFont = getGameTileMetadataFont(
		props.useLargerFont,
		designTokens,
		tokens,
		if props.isUnifiedGameTile then true else nil
	)

	return React.createElement("Frame", {
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.new(
			if props.shouldSizeToContentWidth then 0 else 1,
			0,
			0,
			fn(size_500 + textSizeOffset, props.linesOfText) -- inferred equivalent call
		),
		AutomaticSize = if props.shouldSizeToContentWidth then Enum.AutomaticSize.X else Enum.AutomaticSize.None,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		ClipsDescendants = false,
		BackgroundTransparency = 1,
	}, {
		Text = React.createElement("TextLabel", {
			Text = props.text,
			Size = UDim2.new(
				if props.shouldSizeToContentWidth then 0 else 1,
				0,
				0,
				fn(gameTileMetadataFont.FontSize + textSizeOffset, props.linesOfText) -- inferred equivalent call
			),
			AutomaticSize = if props.shouldSizeToContentWidth then Enum.AutomaticSize.X else Enum.AutomaticSize.None,
			Position = UDim2.new(0, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			TextSize = gameTileMetadataFont.FontSize,
			FontFace = normalizeFontFace(gameTileMetadataFont.Font),
			TextTransparency = default.Transparency,
			TextColor3 = default.Color3,
			TextWrapped = props.TextWrapped or false,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = props.TextYAlignment or Enum.TextYAlignment.Center,
			ClipsDescendants = props.ClipsDescendants,
			RichText = props.RichText,
		}),
	})
end

return GridTileTextFooter