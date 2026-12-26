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
local Images = require(parent4.App.ImageSet.Images)

local Skeleton = Foundation.Skeleton
local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)
local IconSize = require(parent3.ImageSet.Enum.IconSize)
local getIconSizeUDim2 = require(parent3.ImageSet.getIconSizeUDim2)

local ItemSplitTileFooter = Roact.PureComponent:extend("ItemSplitTileFooter")

ItemSplitTileFooter.validateProps = t.strictInterface({
	priceText = t.optional(t.string),
	isOwned = t.optional(t.boolean),
	layoutOrder = t.optional(t.number),
})

function ItemSplitTileFooter:render()
	local priceText = self.props.priceText
	local isOwned = self.props.isOwned
	local image = if isOwned then Images["icons/status/item/owned"] else Images["icons/common/robux_small"]

	return withStyle(function(p)
		local font = p.Font.Body.Font
		local textSize = p.Font.BaseSize * p.Font.Body.RelativeSize
		local theme = p.Theme

		local char = priceText and tonumber(priceText:sub(1, 1)) or priceText == "--"
		local v = priceText and (char or isOwned)
		local iconSizeUDim2 = getIconSizeUDim2(IconSize.Small)
		local xOffset = if v then iconSizeUDim2.Width.Offset + 4 else 0

		return Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, textSize),
			BackgroundTransparency = 1,
			LayoutOrder = self.props.layoutOrder,
		}, {
			Shimmer =
				if not priceText then Roact.createElement(Skeleton, {
					Size = UDim2.new(0.8, 0, 0, textSize),
				}) else nil,

			Icon = v and Roact.createElement(ImageSetComponent.Label, {
				BackgroundTransparency = 1,
				Image = image,
				ImageColor3 = theme.TextMuted.Color,
				ImageTransparency = theme.TextMuted.Transparency,
				Size = iconSizeUDim2,
				Position = UDim2.new(0, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5),
			}),

			TextLabel = priceText and Roact.createElement("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, xOffset, 0, 0),
				Size = UDim2.new(1, -xOffset, 1, 0),
				FontFace = normalizeFontFace(font),
				TextColor3 = theme.TextMuted.Color,
				TextTransparency = theme.TextMuted.Transparency,
				TextSize = textSize,
				Text = priceText,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
			}),
		})
	end)
end

return ItemSplitTileFooter