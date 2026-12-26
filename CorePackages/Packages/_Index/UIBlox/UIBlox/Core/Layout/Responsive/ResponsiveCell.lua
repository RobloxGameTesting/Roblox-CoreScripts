local parent = script.Parent
local parent2 = parent.Parent.Parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)
local t = require(parent3.t)
local LuauPolyfill = require(parent3.LuauPolyfill)
local Object = LuauPolyfill.Object

local ResponsiveLayoutContext = require(parent.ResponsiveLayoutContext)
local ResponsiveLayoutConfigReader = require(parent.ResponsiveLayoutConfigReader)

local ResponsiveCell = Roact.PureComponent:extend("ResponsiveCell")

ResponsiveCell.validateProps = t.interface({
	layoutOrder = t.optional(t.integer),

	zIndex = t.optional(t.integer),

	colspan = t.optional(t.union(t.integer, t.table)),

	rowspan = t.optional(t.union(t.integer, t.table)),

	order = t.optional(t.union(t.integer, t.table)),

	[Roact.Children] = t.optional(t.table),
	gridCellRef = t.optional(t.union(t.table, t.callback)),
})

local function findProp(props, key, breakpoint)
	if breakpoint == nil then
		breakpoint = "default"
	end
	if props[key .. "_" .. breakpoint] ~= nil then
		return props[key .. "_" .. breakpoint]
	end
	if props[key] ~= nil then
		if type(props[key]) == "table" then
			if props[key][breakpoint] ~= nil then
				return props[key][breakpoint]
			end
			return props[key].default
		end

		return props[key]
	end

	return nil
end

function ResponsiveCell:getColspan(breakpoint)
	local prop = findProp(self.props, "colspan", breakpoint)
	return if prop ~= nil then prop else 1
end

function ResponsiveCell:getRowspan(breakpoint)
	local prop = findProp(self.props, "rowspan", breakpoint)
	return if prop ~= nil then prop else 1
end

function ResponsiveCell:getOrder(breakpoint)
	if self.props.layoutOrder then
		return self.props.layoutOrder
	end
	return findProp(self.props, "order", breakpoint)
end

local function round(number, props): number -- 1 equivalent call inferred from this helper
	local rounded = math.floor(number)
	props.subPixelOffset += number - rounded
	local rounded2 = math.floor(props.subPixelOffset + 0.5)
	props.subPixelOffset -= rounded2
	return rounded + rounded2
end

function ResponsiveCell:getSize(xScale, yScale, props): UDim2
	local value = ResponsiveLayoutConfigReader.getValue(props, "gutter") or 0
	if props.multiLine then
		local value2 = ResponsiveLayoutConfigReader.getValue(props, "verticalGutter") or value

		return UDim2.new(xScale, (xScale - 1) * value, yScale, (yScale - 1) * value2)
	end
	local value2 = ResponsiveLayoutConfigReader.getValue(props, "columns") or 1
	if props.scrollable then
		value2 *= math.max(props.pages, 1)
	end

	return UDim2.new(xScale / value2, round((xScale / value2 - 1) * value, props), 1, 0) -- inferred equivalent call
end

function ResponsiveCell:render()
	return Roact.createElement(ResponsiveLayoutContext.Consumer, {
		render = function(props)
			local colspan = self:getColspan(props.breakpoint)
			local rowspan = if props.multiLine then self:getRowspan(props.breakpoint) else 1
			if colspan > 0 and rowspan > 0 then
				local order = self:getOrder(props.breakpoint)
				local name = if order then string.format("ResponsiveCell%02d", order) else "ResponsiveCell"
				local v = props.multiLine and (colspan > 1 or rowspan > 1)
				local responsiveCellInner = Roact.createElement("Frame", {
					Name = if v then nil else name,
					Size = self:getSize(colspan, rowspan, props),
					AutomaticSize = if props.relativeHeight then Enum.AutomaticSize.None else Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					LayoutOrder = order,
					ZIndex = self.props.zIndex,
					[Roact.Ref] = self.props.gridCellRef,
				}, self.props[Roact.Children])

				if v then
					return Roact.createElement("Frame", {
						Name = name,
						BackgroundTransparency = 1,
						LayoutOrder = order,
					}, { ResponsiveCellInner = responsiveCellInner })
				end
				return responsiveCellInner
			end

			return nil
		end,
	})
end

return Roact.forwardRef(function(p, gridCellRef)
	return Roact.createElement(
		ResponsiveCell,
		Object.assign({}, p, { gridCellRef = gridCellRef })
	)
end)