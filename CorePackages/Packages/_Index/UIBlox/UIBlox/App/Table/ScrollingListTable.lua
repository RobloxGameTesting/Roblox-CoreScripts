local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local core = parent3.Core
local parent4 = parent3.Parent

local React = require(parent4.React)
local VirtualizedList = require(parent4.VirtualizedList).VirtualizedList
local Cryo = require(parent4.Cryo)
local withStyle = require(core.Style.withStyle)

local v = {
	selectable = true,
	size = UDim2.fromScale(1, 1),
}

local function ScrollingListTable(p)
	return withStyle(function(p2)
		local joined = Cryo.Dictionary.join(v, p)

		local children = {}
		local cells = joined.cells
		for layoutOrder, content in ipairs(cells) do
			local name = "Cell " .. layoutOrder
			children[name] = React.createElement("Frame", {
				LayoutOrder = layoutOrder,
				Size = UDim2.fromScale(1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutomaticSize = Enum.AutomaticSize.Y,
				Name = name,
			}, {
				Content = content,
				Divider = layoutOrder < #cells and React.createElement("Frame", {
					Size = UDim2.new(1, -24, 0, 1),
					Position = UDim2.new(0, 24, 1, -1),
					BorderSizePixel = 0,
					BackgroundColor3 = p2.Theme.Divider.Color,
					BackgroundTransparency = p2.Theme.Divider.Transparency,
					ZIndex = 100,
				}) or nil,
			})
		end

		return React.createElement(VirtualizedList, {
			Size = joined.size,
			data = children,
			renderItem = function(p)
				return p.item
			end,
			getItemCount = function(_)
				return #cells
			end,
			getItem = function(dict, p: number)
				return dict["Cell " .. tostring(p)]
			end,
			keyExtractor = function(_, p: number): string
				return "Cell " .. tostring(p)
			end,
			style = {
				AnchorPoint = joined.anchorPoint,
				Position = joined.position,
				BackgroundTransparency = 1,
				LayoutOrder = joined.layoutOrder,
				Name = joined.Name or "ListTable",
				ScrollBarThickness = 0,
				Selectable = joined.selectable,
			},
			contentContainerStyle = { BackgroundTransparency = 1 },
		})
	end)
end

return ScrollingListTable