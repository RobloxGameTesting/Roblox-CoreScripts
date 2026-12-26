local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local CatalogRowItemCard = AvatarExperienceCommon.Components.CatalogItemCard.CatalogRowItemCard

local function ItemList(props)
	local tokens = useTokens()
	local children = {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, tokens.Gap.Medium),
		}),
	}
	local size_1200 = tokens.Size.Size_1200
	for layoutOrder, item in props.items do
		local props2 = {
			LayoutOrder = layoutOrder,
			title = item.title,
			presentationSlot = item.presentationSlot,
			priceLineContent = item.priceLineContent,
			headerSize = UDim2.fromOffset(size_1200, size_1200),
			footerSize = UDim2.new(1, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
		}
		children[item.id] = React.createElement(CatalogRowItemCard, props2)
	end
	return React.createElement("Frame", {
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, children)
end

return ItemList