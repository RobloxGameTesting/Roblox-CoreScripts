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
local Images = require(parent4.App.ImageSet.Images)
local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)

local ItemTileEnums = require(parent2.Enum.ItemTileEnums)

local ItemRestrictionStatus = Roact.PureComponent:extend("ItemRestrictionStatus")

local vector2 = Vector2.new(50, 20)
local vector2_2 = Vector2.new(8, 8)

ItemRestrictionStatus.validateProps = t.strictInterface({
	restrictionTypes = t.map(ItemTileEnums.Restriction.isEnumValue, t.boolean),

	restrictionInfo = t.optional(t.table),
})

local function getAdditionalText(restrictionTypes, restrictionInfo) -- 1 equivalent call inferred from this helper
	local text = ""

	if restrictionTypes[ItemTileEnums.Restriction.LimitedUnique] then
		text = "#"
	end

	if restrictionTypes[ItemTileEnums.Restriction.Collectible] then
		return "#"
	end

	if restrictionInfo and restrictionInfo.limitedSerialNumber then
		text ..= " " .. restrictionInfo.limitedSerialNumber
	end

	return text
end

local function getRestrictionIcon(restrictionTypes) -- 1 equivalent call inferred from this helper
	if restrictionTypes[ItemTileEnums.Restriction.Collectible] then
		return Images["icons/status/item/limited"]
	end

	if
		restrictionTypes[ItemTileEnums.Restriction.Limited]
		or restrictionTypes[ItemTileEnums.Restriction.LimitedUnique]
	then
		return Images["icons/status/item/limited"]
	end

	return nil
end

function ItemRestrictionStatus:render()
	return withStyle(function(props)
		local theme = props.Theme
		local font = props.Font
		local tokens = props.Tokens

		local restrictionInfo = self.props.restrictionInfo
		local restrictionTypes = self.props.restrictionTypes
		local additionalText = getAdditionalText(restrictionTypes, restrictionInfo) -- inferred equivalent call
		local captionHeaderFont = font.CaptionHeader.Font
		local textSize = font.BaseSize * font.CaptionHeader.RelativeSize
		local textSize2 = GetTextSize(additionalText, textSize, captionHeaderFont, vector2)
		local restrictionIcon = getRestrictionIcon(restrictionTypes) -- inferred equivalent call
		local vector = restrictionIcon and restrictionIcon.ImageRectSize / Images.ImagesResolutionScale
			or Vector2.new(0, 0)

		local xOffset = vector.X + textSize2.X + vector2_2.X
		local yOffset = math.max(vector.Y, textSize2.Y) + vector2_2.Y

		return Roact.createElement(ImageSetComponent.Label, {
			AnchorPoint = Vector2.new(0, 1),
			BackgroundTransparency = 1,
			Image = Images["component_assets/circle_17"],
			ImageColor3 = theme.UIDefault.Color,
			ImageTransparency = theme.UIDefault.Transparency,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(8, 8, 9, 9),
			Position = UDim2.new(0, tokens.Size.Size_200, 1, -tokens.Size.Size_200),
			Size = UDim2.new(0, xOffset, 0, yOffset),
		}, {
			Icon = restrictionIcon and Roact.createElement(ImageSetComponent.Label, {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Image = restrictionIcon,
				ImageColor3 = theme.IconEmphasis.Color,
				ImageTransparency = theme.IconEmphasis.Transparency,
				Position = UDim2.new(0, vector2_2.X / 2, 0.5, 0),
				Size = UDim2.new(0, vector.X, 0, vector.Y),
			}),

			Text = Roact.createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = normalizeFontFace(captionHeaderFont),
				TextSize = textSize,
				Text = additionalText,
				TextColor3 = theme.TextMuted.Color,
				TextTransparency = theme.TextMuted.TextTransparency,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				Position = UDim2.new(0, vector.X, 0, 0),
				Size = UDim2.new(0, textSize2.X + 10, 1, 0),
			}),
		})
	end)
end

return ItemRestrictionStatus