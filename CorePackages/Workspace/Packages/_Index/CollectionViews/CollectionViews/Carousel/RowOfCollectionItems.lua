local parent = script:FindFirstAncestor("CollectionViews").Parent
local React = require(parent.React)
local ArgCheck = require(parent.ArgCheck)

local function RowOfCollectionItems(props)
	local children = React.useMemo(
		function()
			if props.numToRender == 0 or props.numItemsForSizing == 0 then
				return nil
			end

			local v = props.startingIndex - 1
			local result = {}

			local numItemsForSizing = props.numItemsForSizing
			local v2 = numItemsForSizing - 1

			local rounded = math.floor(v2 / numItemsForSizing * props.columnGap)
			local udim = UDim2.new(1 / numItemsForSizing, -rounded, 1, 0)

			local difference = rounded * numItemsForSizing - props.columnGap * v2
			local offset = props.columnGap + difference / v2

			result.Layout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, offset),
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
			})

			if v > 0 then
				result.Padding = React.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(
						v * udim.X.Scale,
						(v - 1) * offset + v * udim.X.Offset,
						0,
						0
					),
					LayoutOrder = 0,
				})
			end

			ArgCheck.assert(props.startingIndex >= 1 and props.startingIndex <= #props.items)
			ArgCheck.assert(props.endingIndex >= props.startingIndex and props.endingIndex <= #props.items)

			for i = props.startingIndex, props.endingIndex do
				if i >= 1 and i <= #props.items then
					local item = props.items[i]
					local item2, v3 = props.renderItem(item, i, udim)
					local text = v3 .. tostring(i % props.numToRender + 1)
					result[text] = item2
				end
			end

			return result
		end,
		{
			props.columnGap,
			props.startingIndex,
			props.endingIndex,
			props.items,
			props.numToRender,
			props.renderItem,
			props.sideMargin,
			props.totalItemsOnCanvas,
			props.numItemsForSizing,
		}
	)

	return React.createElement(React.Fragment, nil, children)
end

return React.memo(RowOfCollectionItems)