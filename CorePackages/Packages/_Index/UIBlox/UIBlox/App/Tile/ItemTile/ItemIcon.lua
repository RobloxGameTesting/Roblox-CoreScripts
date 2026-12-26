local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)
local withStyle = require(parent4.Core.Style.withStyle)

local Images = require(parent4.App.ImageSet.Images)
local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)
local ItemTileEnums = require(parent2.Enum.ItemTileEnums)

local ItemIcon = Roact.PureComponent:extend("ItemIcon")

local images = {
	[ItemTileEnums.ItemIconType.AnimationBundle] = Images["icons/status/item/bundle"],
	[ItemTileEnums.ItemIconType.Bundle] = Images["icons/status/item/bundle"],
	[ItemTileEnums.ItemIconType.DynamicHead] = Images["icons/status/dynamicHead_small"],
}

local function isValidItemIconType(key)
	if images[key] then
		return true
	end

	return false, "Unknown ItemType " .. key
end

ItemIcon.validateProps = t.strictInterface({
	itemIconType = t.intersection(ItemTileEnums.ItemIconType.isEnumValue, isValidItemIconType),
})

function ItemIcon:render()
	local itemIconType = self.props.itemIconType

	local image = images[itemIconType]
	local vector = image.ImageRectSize / Images.ImagesResolutionScale

	return withStyle(function(p)
		local theme = p.Theme
		local tokens = p.Tokens

		return Roact.createElement(ImageSetComponent.Label, {
			AnchorPoint = Vector2.new(1, 1),
			BackgroundTransparency = 1,
			Image = image,
			ImageColor3 = theme.IconEmphasis.Color,
			ImageTransparency = theme.IconEmphasis.Transparency,
			Position = UDim2.new(1, -tokens.Size.Size_200, 1, -tokens.Size.Size_200),
			Size = UDim2.new(0, vector.X, 0, vector.Y),
		})
	end)
end

return ItemIcon