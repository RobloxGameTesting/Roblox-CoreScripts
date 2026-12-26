local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)
local Foundation = require(parent5.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local withStyle = require(parent4.Core.Style.withStyle)

local GetTextSize = require(parent4.Core.Text.GetTextSize)
local GetFontFromFontStyle = require(parent4.Core.Text.GetFontFromFontStyle)
local Images = require(parent4.App.ImageSet.Images)
local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)
local ItemTileEnums = require(parent2.Enum.ItemTileEnums)

local ItemTileStatus = Roact.PureComponent:extend("ItemTileStatus")

local vector2 = Vector2.new(50, 20)
local vector2_2 = Vector2.new(10, 6)

ItemTileStatus.validateProps = t.strictInterface({
	statusText = t.string,

	statusStyle = ItemTileEnums.StatusStyle.isEnumValue,
})

local function getStyle(theme, statusStyle)
	if statusStyle == ItemTileEnums.StatusStyle.Info then
		return {
			Background = theme.SystemPrimaryDefault,
			Text = theme.SystemPrimaryContent,
		}
	elseif statusStyle == ItemTileEnums.StatusStyle.Alert then
		return {
			Background = theme.Alert,
			Text = theme.TextEmphasis,
		}
	end
	return {
		Background = theme.SystemPrimaryDefault,
		Text = theme.SystemPrimaryContent,
	}
end

function ItemTileStatus:render()
	return withStyle(function(props)
		local theme = props.Theme
		local font = props.Font
		local tokens = props.Tokens

		local statusText = self.props.statusText
		local statusStyle = self.props.statusStyle

		local font2 = GetFontFromFontStyle(font.CaptionHeader)
		local textSize = font.BaseSize * font.CaptionHeader.RelativeSize
		local textSize2 = GetTextSize(statusText, textSize, font2, vector2)

		local style = getStyle(theme, statusStyle)

		return Roact.createElement(ImageSetComponent.Label, {
			BackgroundTransparency = 1,
			Image = Images["component_assets/circle_17"],
			ImageColor3 = style.Background.Color,
			ImageTransparency = style.Background.Transparency,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(8, 8, 9, 9),
			Position = UDim2.new(0, tokens.Size.Size_200, 0, tokens.Size.Size_200),
			Size = UDim2.new(0, textSize2.X + vector2_2.X, 0, textSize2.Y + vector2_2.Y),
		}, {
			Text = Roact.createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = normalizeFontFace(font2),
				TextSize = textSize,
				Text = statusText,
				TextColor3 = style.Text.Color,
				TextTransparency = style.Text.TextTransparency,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				Size = UDim2.new(1, 0, 1, 0),
			}),
		})
	end)
end

return ItemTileStatus