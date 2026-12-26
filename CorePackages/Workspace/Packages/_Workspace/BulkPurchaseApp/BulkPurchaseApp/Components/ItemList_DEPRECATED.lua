local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)

local useDesignTokens = require(parent.Style).useDesignTokens

local Item = require(script.Parent.Item)

local function ItemList_DEPRECATED(props)
	local designTokens = useDesignTokens()

	local children = {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, designTokens.Size.Size_300),
		}),
	}
	for layoutOrder, item in props.items do
		children[item.id] = React.createElement(Item, {
			name = item.name,
			image = item.image,
			endSlot = item.endSlot,
			LayoutOrder = layoutOrder,
		})
	end
	return React.createElement("Frame", {
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, children)
end

return ItemList_DEPRECATED