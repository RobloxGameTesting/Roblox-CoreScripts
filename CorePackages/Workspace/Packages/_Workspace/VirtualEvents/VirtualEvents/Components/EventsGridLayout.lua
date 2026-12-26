local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local Cryo = require(VirtualEvents.Parent.Cryo)
local React = require(VirtualEvents.Parent.React)

local v = {
	itemPadding = UDim.new(0, 12),
	numItemsShown = math.huge,
}

local function EventsGridLayout(p)
	local joined = Cryo.Dictionary.join(v, p)

	local children = React.useMemo(function()
		local children = {}
		for i = 1, joined.numItemsShown do
			local content = joined.items[i]

			children[i] = React.createElement("Frame", {
				LayoutOrder = i,
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
			}, { Content = content })
		end
		return children
	end, { joined.items, joined.numItemsShown })

	local elements = React.useMemo(function()
		local elements = {}

		for i = 1, #children, 2 do
			local child = children[i]
			local child2 = children[i + 1]

			local element = React.createElement("Frame", {
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = i,
			}, {
				Layout = React.createElement("UIListLayout", {
					Padding = joined.itemPadding,
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
				}),
				CellFrame1 = React.createElement("Frame", {
					Size = UDim2.new(0.5, -joined.itemPadding.Offset / 2, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					LayoutOrder = 1,
				}, {
					Item = React.createElement(React.Fragment, nil, child),
				}),
				CellFrame2 = child2 and React.createElement("Frame", {
					Size = UDim2.new(0.5, -joined.itemPadding.Offset / 2, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					LayoutOrder = 2,
				}, {
					Item = React.createElement(React.Fragment, nil, child2),
				}),
			})
			elements["Row" .. math.ceil(i / 2)] = element
		end
		return elements
	end, { joined.items, children })

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		Layout = React.createElement("UIListLayout", {
			Padding = joined.itemPadding,
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
		}),
		Rows = React.createElement(React.Fragment, nil, elements),
	})
end

return EventsGridLayout