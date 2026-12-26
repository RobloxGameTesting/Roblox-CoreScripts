local ItemDetails = script:FindFirstAncestor("ItemDetails")
local parent = ItemDetails.Parent

local React = require(parent.React)
local ItemInfoRow = require(script.Parent.ItemInfoRow)
local Cryo = require(parent.Cryo)

local function ItemInfoList(props)
	local children = {
		layout = React.createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
		}),
	}
	for layoutOrder, v in props.rowData do
		local props2 = v
		props2 = Cryo.Dictionary.join(props2, {
			LayoutOrder = layoutOrder,
			hideDivider = next(props.rowData, layoutOrder) == nil,
		})
		table.insert(children, React.createElement(ItemInfoRow, props2))
	end
	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
	}, children)
end

return ItemInfoList