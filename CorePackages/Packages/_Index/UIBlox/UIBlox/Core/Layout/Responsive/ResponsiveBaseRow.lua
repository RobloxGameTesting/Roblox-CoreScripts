local parent = script.Parent
local parent2 = parent.Parent.Parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)
local t = require(parent3.t)
local LuauPolyfill = require(parent3.LuauPolyfill)
local Object = LuauPolyfill.Object

local ResponsiveLayoutContext = require(parent.ResponsiveLayoutContext)
local ResponsiveLayoutConfigReader = require(parent.ResponsiveLayoutConfigReader)

local ResponsiveBaseRow = Roact.PureComponent:extend("ResponsiveBaseRow")

local function multilineScrollingValidator(props)
	if props.multiLine and props.scrollable then
		return false, "multiLine can't be scrollable"
	end
	return true
end

ResponsiveBaseRow.validateProps = t.strictInterface({
	kind = t.optional(t.string),

	layoutOrder = t.optional(t.integer),

	zIndex = t.optional(t.number),

	scrollable = t.optional(t.boolean),

	clipsDescendants = t.optional(t.boolean),
	selectable = t.optional(t.boolean),
	pages = t.optional(t.numberPositive),

	multiLine = t.optional(t.boolean),

	lines = t.optional(t.intersection(t.integer, t.numberMin(0))),

	paddingTopLines = t.optional(t.intersection(t.integer, t.numberMin(0))),

	relativeHeight = t.optional(t.UDim),

	scrollingFrameRef = t.optional(t.table),
	[Roact.Children] = t.optional(t.table),
	gridBasicRowRef = t.optional(t.union(t.table, t.callback)),
})

ResponsiveBaseRow.defaultProps = {
	kind = "default",
	scrollable = false,
	selectable = false,
	clipsDescendants = true,
	multiLine = false,
}

function ResponsiveBaseRow:renderChildrenWithPadding(offset, dt)
	local lines = self.props.lines or 1
	local paddingTopLines = self.props.paddingTopLines or 0
	return Object.assign(
		{
			_uiblox_grid_padding_ = Roact.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, offset),
				PaddingRight = UDim.new(0, offset),
				PaddingTop = if self.props.multiLine and paddingTopLines > 0 and lines > 0
					then UDim.new(paddingTopLines / lines, paddingTopLines / lines * dt)
					else nil,
			}),
		},
		self.props[Roact.Children]
	)
end

function ResponsiveBaseRow:renderChildrenMultiline(fillDirectionMaxCells, value, xOffset, yOffset)
	local lines = self.props.lines or 1
	if self.props.paddingTopLines then
		lines -= self.props.paddingTopLines
	end
	lines = math.max(lines, 1)
	return Object.assign({
		_uiblox_grid_layout_ = Roact.createElement("UIGridLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirectionMaxCells = fillDirectionMaxCells,
			CellSize = UDim2.new(
				1 / fillDirectionMaxCells,
				math.floor((1 - fillDirectionMaxCells) / fillDirectionMaxCells * xOffset),
				1 / lines,
				math.floor((1 - lines) / lines * yOffset)
			),
			CellPadding = UDim2.fromOffset(xOffset, yOffset),
		}),
	}, self:renderChildrenWithPadding(value, yOffset))
end

function ResponsiveBaseRow:renderChildren(scrollable, value, offset, value2)
	local children = Object.assign({
		_uiblox_grid_layout_ = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, offset),
		}),
	}, self:renderChildrenWithPadding(value, value2))
	if scrollable then
		local pages = self.props.pages or 1
		return {
			ResponsiveRowScroller = Roact.createElement("ScrollingFrame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ScrollingDirection = Enum.ScrollingDirection.X,
				ScrollBarThickness = 0,

				CanvasSize = UDim2.new(pages, (pages - 1) * (offset - 2 * value), 1, 0),
				AutomaticCanvasSize = self.props.pages and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
				Selectable = self.props.selectable,
				ClipsDescendants = self.props.clipsDescendants,
				[Roact.Ref] = self.props.scrollingFrameRef,
			}, children),
		}
	end
	return children
end

local function applyUDim(value, offset) -- 2 equivalent calls inferred from this helper
	return value.Scale * offset + value.Offset
end

function ResponsiveBaseRow:getSize(relativeHeight, value, value2, value3, value4): UDim2
	if relativeHeight == nil then
		return UDim2.fromScale(1, 0)
	end
	local yScale = relativeHeight.Scale / value4

	local difference = (value - 2 * value3) / value4 - value
	local yOffset = applyUDim(relativeHeight, difference) -- inferred equivalent call

	if self.props.multiLine and self.props.lines then
		if self.props.lines == 0 then
			return UDim2.fromScale(1, 0)
		end
		yScale *= self.props.lines
		yOffset *= self.props.lines

		yOffset += (self.props.lines - 1) * value2
	end
	return UDim2.new(1, 0, yScale, yOffset)
end

function ResponsiveBaseRow:render()
	assert(multilineScrollingValidator(self.props))
	local relativeHeight = self.props.relativeHeight
	local scrollable = self.props.scrollable
	local multiLine = self.props.multiLine
	local text =
		if self.props.layoutOrder then string.format("ResponsiveRow%02d", self.props.layoutOrder) else "ResponsiveRow"

	return Roact.createElement(ResponsiveLayoutContext.Consumer, {
		render = function(p)
			local value = Object.assign({}, p, {
				kind = self.props.kind or Object.None,
				scrollable = scrollable,
				pages = self.props.pages or 1,
				multiLine = multiLine,
				relativeHeight = relativeHeight,
				subPixelOffset = 0,
			})

			if not relativeHeight then
				relativeHeight = ResponsiveLayoutConfigReader.getValue(value, "relativeHeight")
				value.relativeHeight = relativeHeight
			end
			local value2 = ResponsiveLayoutConfigReader.getValue(value, "width")
			local value3 = ResponsiveLayoutConfigReader.getValue(value, "gutter") or 0
			local value4 = ResponsiveLayoutConfigReader.getValue(value, "verticalGutter") or value3
			local value5 = ResponsiveLayoutConfigReader.getValue(value, "margin") or 0
			local value6 = ResponsiveLayoutConfigReader.getValue(value, "columns") or 1
			local v = relativeHeight and (not multiLine or self.props.lines)
			local size = self:getSize(relativeHeight, value3, value4, value5, value6)
			return Roact.createElement(ResponsiveLayoutContext.Provider, { value = value }, {
				[text] = Roact.createElement(
					"Frame",
					{
						Size = size,
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						AutomaticSize = if v then Enum.AutomaticSize.None else Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						LayoutOrder = self.props.layoutOrder,
						ZIndex = self.props.zIndex,
						[Roact.Ref] = self.props.gridBasicRowRef,
					},
					Object.assign(
						{
							_uiblox_grid_maxwidth_ = if value2
								then Roact.createElement("UISizeConstraint", {
									MaxSize = Vector2.new(
										value2,
										if relativeHeight then applyUDim(size.Y, value2) else math.huge -- inferred equivalent call
									),
								})
								else nil,
						},
						if multiLine then self:renderChildrenMultiline(value6, value5, value3, value4) else self:renderChildren(scrollable, value5, value3, value4)
					)
				),
			})
		end,
	})
end

return Roact.forwardRef(function(p, gridBasicRowRef)
	return Roact.createElement(
		ResponsiveBaseRow,
		Object.assign({}, p, { gridBasicRowRef = gridBasicRowRef })
	)
end)