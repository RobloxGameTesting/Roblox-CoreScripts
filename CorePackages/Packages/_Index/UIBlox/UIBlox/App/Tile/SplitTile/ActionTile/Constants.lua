local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local StyleTypes = require(parent4.Style.StyleTypes)
local Fonts = require(parent4.Style.Fonts)

local function getDefaultStyleProps(p)
	assert(p.Tokens ~= nil, "Design token support is not enabled!")
	return {
		backgroundColor = {
			Color = p.Tokens.Color.Surface.Surface_300.Color3,
			Transparency = p.Tokens.Color.Surface.Surface_300.Transparency,
		},
		border = {
			BorderColor = {
				Color = p.Tokens.Color.Stroke.Emphasis.Color3,
				Transparency = p.Tokens.Color.Stroke.Emphasis.Transparency,
			},
			CornerRadius = UDim.new(0, p.Tokens.Radius.Medium),
			Width = p.Tokens.Stroke.Standard,
		},
		topContentPadding = {
			Left = p.Tokens.Padding.None,
			Right = p.Tokens.Padding.None,
			Top = p.Tokens.Padding.None,
			Bottom = p.Tokens.Padding.None,
		},
		overlayColors = {},
		selectionCursorPadding = {
			Left = 0,
			Right = 0,
			Top = 0,
			Bottom = 0,
		},
		contentGap = p.Tokens.Size.Size_100,
		titleFont = p.Font.Header2,
		titleTextColor = {
			Color = p.Tokens.Color.Content.Emphasis.Color3,
			Transparency = p.Tokens.Color.Content.Emphasis.Transparency,
		},
		iconSize = p.Tokens.Size.Size_900,
		iconImageColor = {
			Color = p.Tokens.Color.Content.Emphasis.Color3,
			Transparency = p.Tokens.Color.Content.Emphasis.Transparency,
		},

		dropShadow = {
			Position = UDim2.new(0.5, 0, 0.5, 2),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(1, 10, 1, 12),
			ImageColor = {
				Color = p.Tokens.Color.Common.Shadow.Color3,
				Transparency = p.Tokens.Color.Common.Shadow.Transparency,
			},
			ImageAssetName = "component_assets/dropshadow_24_6",
			SliceCenter = Rect.new(18, 18, 18, 18),
		},
	}
end

return { getDefaultStyleProps = getDefaultStyleProps }