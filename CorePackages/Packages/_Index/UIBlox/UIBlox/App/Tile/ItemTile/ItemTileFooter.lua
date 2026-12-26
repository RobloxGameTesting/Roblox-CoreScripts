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

local ItemTileFooter = Roact.PureComponent:extend("ItemTileFooter")

ItemTileFooter.validateProps = t.strictInterface({
	priceText = t.optional(t.string),

	isOwned = t.optional(t.boolean),
})

function ItemTileFooter:render()
	local priceText = self.props.priceText
	local isOwned = self.props.isOwned

	local image = Images["icons/common/robux_small"]
	if isOwned then
		image = Images["icons/status/item/owned"]
	end
	return withStyle(function(p)
		local font = p.Font.SubHeader1.Font
		local textSize = p.Font.BaseSize * p.Font.SubHeader1.RelativeSize
		local theme = p.Theme

		local vector = image.ImageRectSize / Images.ImagesResolutionScale

		local char = priceText and tonumber(priceText:sub(1, 1))
		local v = priceText and (char or isOwned)
		local x = 0
		if v then
			x = vector.X + 4
		end

		return Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			Shimmer = not priceText and Roact.createElement(Skeleton, {
				Size = UDim2.new(0.8, 0, 0, textSize),
			}),

			icon = v and Roact.createElement(ImageSetComponent.Label, {
				BackgroundTransparency = 1,
				Image = image,
				ImageColor3 = theme.IconEmphasis.Color,
				ImageTransparency = theme.IconEmphasis.Transparency,
				Size = UDim2.new(0, vector.X, 0, vector.Y),
			}),

			TextLabel = priceText and Roact.createElement("TextLabel", {
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,
				Position = UDim2.new(1, 0, 0, 0),
				Size = UDim2.new(1, -x, 1, 0),
				FontFace = normalizeFontFace(font),
				TextColor3 = theme.SecondaryContent.Color,
				TextTransparency = theme.SecondaryContent.Transparency,
				TextSize = textSize,
				Text = priceText,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
			}),
		})
	end)
end

return ItemTileFooter