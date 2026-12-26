local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local core = parent3.Core
local parent4 = parent3.Parent

local t = require(parent4.t)
local Roact = require(parent4.Roact)
local withStyle = require(core.Style.withStyle)

local ListTable = Roact.PureComponent:extend("ListTable")

ListTable.validateProps = t.strictInterface({
	layoutOrder = t.optional(t.integer),

	size = t.optional(t.UDim2),

	showDividers = t.optional(t.boolean),

	dividerStartOffset = t.optional(t.number),

	anchorPoint = t.optional(t.Vector2),

	position = t.optional(t.UDim2),

	automaticSize = t.optional(t.enum(Enum.AutomaticSize)),

	cells = t.array(t.table),
})

ListTable.defaultProps = {
	showDividers = true,
	dividerStartOffset = 24,
}

function ListTable:render()
	return withStyle(function(p)
		local size = self.props.size
		local automaticSize = self.props.automaticSize
		if not size then
			if automaticSize then
				if automaticSize == Enum.AutomaticSize.X then
					size = UDim2.fromScale(0, 1)
				elseif automaticSize == Enum.AutomaticSize.Y then
					size = UDim2.fromScale(1, 0)
				elseif automaticSize == Enum.AutomaticSize.XY then
					size = UDim2.fromScale(0, 0)
				else
					size = UDim2.fromScale(1, 1)
				end
			else
				size = UDim2.fromScale(1, 1)
			end
		end

		local children = {
			ListLayout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
			}),
		}

		local cells = self.props.cells
		for layoutOrder, content in ipairs(cells) do
			local text = "Cell " .. layoutOrder
			local v = self.props.showDividers and layoutOrder < #cells
			children[text] = Roact.createElement("Frame", {
				LayoutOrder = layoutOrder,
				Size = UDim2.fromScale(1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutomaticSize = Enum.AutomaticSize.Y,
			}, {
				Content = content,
				Divider = v and Roact.createElement("Frame", {
					Size = UDim2.new(1, -self.props.dividerStartOffset, 0, 1),
					Position = UDim2.new(0, self.props.dividerStartOffset, 1, -1),
					BorderSizePixel = 0,
					BackgroundColor3 = p.Theme.Divider.Color,
					BackgroundTransparency = p.Theme.Divider.Transparency,
					ZIndex = 100,
				}) or nil,
			})
		end

		return Roact.createElement("Frame", {
			LayoutOrder = self.props.layoutOrder,
			Size = size,
			AutomaticSize = automaticSize,
			AnchorPoint = self.props.anchorPoint,
			Position = self.props.position,
			BackgroundTransparency = 1,
		}, children)
	end)
end

return ListTable