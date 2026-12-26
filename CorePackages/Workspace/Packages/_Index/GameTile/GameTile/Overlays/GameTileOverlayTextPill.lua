local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local Style = require(parent.Style)
local Colors = Style.Colors
local LightTheme = Style.Themes.LightTheme
local GetTextSize = Style.GetTextSize
local useDesignTokens = Style.useDesignTokens

local function GameTileOverlayTextPill(props)
	if not props.text or string.len(props.text) == 0 then
		return nil
	end

	local designTokens = useDesignTokens()

	local size_200 = designTokens.Size.Size_200
	local size_150 = designTokens.Size.Size_150

	local font = designTokens.Typography.HeadingLarge.Font
	local fontSize_300 = designTokens.FontSize.FontSize_300

	local textSize = React.useMemo(function()
		return GetTextSize(props.text, fontSize_300, font, Vector2.new(math.huge, math.huge))
	end, { props.text, fontSize_300, font })

	return React.createElement("Frame", {
		BackgroundColor3 = Colors.White,
		BackgroundTransparency = 0.1,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		AutomaticSize = Enum.AutomaticSize.XY,
	}, {
		Corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		UIPadding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, size_150),
			PaddingLeft = UDim.new(0, size_200),
			PaddingBottom = UDim.new(0, size_150),
			PaddingRight = UDim.new(0, size_200),
		}),
		TextLabel = React.createElement("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(textSize.X, textSize.Y),
			Text = props.text,
			TextColor3 = LightTheme.TextEmphasis.Color3,
			FontFace = normalizeFontFace(font),
			TextSize = fontSize_300,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextWrapped = false,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, {
			UISizeConstraint = React.createElement("UISizeConstraint", {
				MaxSize = props.maxWidthBinding:map(function(value: number): Vector2?
					local x = value - size_200 * 2
					return if x > 0 then Vector2.new(x, textSize.Y) else nil
				end),
			}),
		}),
	})
end

return GameTileOverlayTextPill