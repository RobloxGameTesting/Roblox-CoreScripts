local parent = script.Parent
local parent2 = parent.Parent.Parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)
local t = require(parent3.t)
local LuauPolyfill = require(parent3.LuauPolyfill)
local Object = LuauPolyfill.Object
local Array = LuauPolyfill.Array
local UIBloxConfig = require(parent2.UIBloxConfig)

local ResponsiveLayoutContext = require(parent.ResponsiveLayoutContext)
local ResponsiveLayoutConfigReader = require(parent.ResponsiveLayoutConfigReader)
local ResponsiveBaseRow = require(parent.ResponsiveBaseRow)
local ResponsiveCell = require(parent.ResponsiveCell)

local ResponsiveRow = Roact.PureComponent:extend("ResponsiveRow")

ResponsiveRow.validateProps = t.strictInterface({
	kind = t.optional(t.string),

	layoutOrder = t.optional(t.integer),

	zIndex = t.optional(t.number),

	scrollable = t.optional(t.boolean),

	clipsDescendants = t.optional(t.boolean),

	selectable = t.optional(t.boolean),

	multiLine = t.optional(t.boolean),

	displayLines = t.optional(t.NumberRange),

	relativeHeight = t.optional(t.UDim),

	data = t.optional(t.any),

	getItem = t.optional(t.callback),

	getItemCount = t.optional(t.callback),

	renderItem = t.optional(t.callback),

	keyExtractor = t.optional(t.callback),

	getCellColspan = t.optional(t.callback),

	getCellRowspan = t.optional(t.callback),

	getCellOrder = t.optional(t.callback),

	scrollingFrameRef = t.optional(t.table),
	forwardedRef = t.optional(t.union(t.table, t.callback)),
})

ResponsiveRow.defaultProps = {
	kind = "default",
	multiLine = false,
	data = {},
	getItem = function(data, key, _)
		if type(data) == "table" then
			return data[key]
		end
		return nil
	end,

	renderItem = function(item, _)
		return item
	end,
	getCellColspan = function(_, _)
		return nil
	end,
	getCellRowspan = function(_, _)
		return nil
	end,
	getCellOrder = function(_, _)
		return nil
	end,
}

local function countItems(props, p)
	if props.getItemCount then
		return props.getItemCount(props.data, p)
	elseif props.getItem == ResponsiveRow.defaultProps.getItem then
		return #props.data
	end
	for i = 1, p.columns do
		if props.getItem(props.data, i, p) == nil then
			return i - 1
		end
	end
	return p.columns
end

local function resolveCellProp(callback, item, p, p2) -- 3 equivalent calls inferred from this helper
	if callback then
		local result = callback(item, p)
		if result ~= nil then
			if type(result) ~= table then
				return result
			end

			local breakpoint = p.breakpoint or "default"
			if result[breakpoint] ~= nil then
				return result[breakpoint]
			elseif result.default ~= nil then
				return result.default
			end
		end
	end

	return p2
end

local function addPaddingCells(list, p)
	local set = {}
	local function shouldSkip(len) -- 1 equivalent call inferred from this helper
		local rounded = math.floor(len / p.columns)
		local difference = len - rounded * p.columns
		return set[string.format("%d,%d", difference, rounded)]
	end
	local function setSkip(len, colspan, rowspan)
		local start = math.floor(len / p.columns)
		local start2 = len - start * p.columns
		for i = start2, start2 + colspan - 1 do
			for j = start, start + rowspan - 1 do
				set[string.format("%d,%d", i, j)] = true
			end
		end
	end
	return Array.reduce(list, function(list, value)
		while shouldSkip(#list) do -- inferred equivalent call
			table.insert(list, {
				order = #list + 1,
			})
		end
		if value.colspan > 1 or value.rowspan > 1 then
			setSkip(#list, value.colspan, value.rowspan)
		end
		table.insert(
			list,
			Object.assign({}, value, {
				order = #list + 1,
			})
		)

		return list
	end, {})
end

local function formatCellKey(p, p2: number): string -- 2 equivalent calls inferred from this helper
	local rounded = math.floor(math.log10(p2) + 1)
	return string.format("ResponsiveRowCell%0" .. rounded .. "d", p)
end

function filterDisplayedCells(list, p, displayLines)
	local v = (displayLines.Min - 1) * p.columns + 1
	local product = displayLines.Max * p.columns

	local filtered = Array.filter(list, function(_, p)
		return p >= v and p <= product
	end)
	local product2 = (displayLines.Max - displayLines.Min + 1) * p.columns

	return Array.map(filtered, function(p, _)
		return Object.assign({}, p, {
			key = formatCellKey((p.order - 1) % product2 + 1, product2), -- inferred equivalent call
		})
	end)
end

function ResponsiveRow:init()
	self.itemCache = {}
end

function ResponsiveRow:renderChildren(p)
	local list = {}
	local itemCache = {}
	local v = 1
	local v2 = 1
	for i = 1, countItems(self.props, p) do
		local item = self.props.getItem(self.props.data, i, p)
		local keyExtractor
		local cell
		if self.props.keyExtractor then
			keyExtractor = self.props.keyExtractor(item, i, p)
		end
		if keyExtractor and self.itemCache[keyExtractor] then
			cell = self.itemCache[keyExtractor]
		end
		if not cell then
			cell = self.props.renderItem(item, p)
		end
		if keyExtractor then
			itemCache[keyExtractor] = cell
		end
		table.insert(list, {
			colspan = resolveCellProp(self.props.getCellColspan, item, p, 1), -- inferred equivalent call
			rowspan = resolveCellProp(self.props.getCellRowspan, item, p, 1), -- inferred equivalent call
			order = resolveCellProp(self.props.getCellOrder, item, p, i), -- inferred equivalent call
			cell = cell,
		})
	end
	self.itemCache = itemCache
	if self.props.multiLine then
		Array.sort(list, function(a, b)
			return a.order - b.order
		end)
		list = addPaddingCells(list, p)
		v = math.ceil(#list / p.columns)
		if self.props.displayLines then
			list = filterDisplayedCells(list, p, self.props.displayLines)
		end
	elseif self.props.scrollable then
		local reduced = Array.reduce(list, function(p, value)
			return p + value.colspan
		end, 0)
		v2 = reduced / p.columns
	end

	if UIBloxConfig.setZIndexOnGridCells then
		for i = 1, #list do
			list[i].zIndex = #list + 2 - i
		end
	end

	return Array.map(list, function(props, index)
		return Roact.createElement(ResponsiveCell, {
			key = props.key or formatCellKey(index, #list), -- inferred equivalent call
			colspan = props.colspan,
			rowspan = props.rowspan,
			order = props.order,
			zIndex = props.zIndex,
		}, { ResponsiveItem = props.cell })
	end), v2, v
end

function ResponsiveRow:render()
	return Roact.createElement(ResponsiveLayoutContext.Consumer, {
		render = function(p)
			local result = Object.assign({}, p, {
				kind = self.props.kind or Object.None,
			})
			local children, pages, lines = self:renderChildren({
				breakpoint = result.breakpoint,
				kind = result.kind,

				width = ResponsiveLayoutConfigReader.getValue(result, "width") or 1,
				columns = ResponsiveLayoutConfigReader.getValue(result, "columns") or 1,
				margin = ResponsiveLayoutConfigReader.getValue(result, "margin") or 1,
				gutter = ResponsiveLayoutConfigReader.getValue(result, "gutter") or 1,
				verticalGutter = ResponsiveLayoutConfigReader.getValue(result, "verticalGutter"),
			})
			return Roact.createElement(ResponsiveBaseRow, {
				kind = self.props.kind,
				layoutOrder = self.props.layoutOrder,
				zIndex = self.props.zIndex,
				scrollable = self.props.scrollable,
				clipsDescendants = self.props.clipsDescendants,
				selectable = self.props.selectable,
				pages = pages,
				multiLine = self.props.multiLine,
				lines = lines,
				paddingTopLines = if self.props.multiLine and self.props.displayLines
					then math.max(self.props.displayLines.Min - 1, 0)
					else nil,

				relativeHeight = self.props.relativeHeight,
				scrollingFrameRef = self.props.scrollingFrameRef,
				[Roact.Ref] = self.props.forwardedRef,
			}, children)
		end,
	})
end

return Roact.forwardRef(function(p, forwardedRef)
	return Roact.createElement(
		ResponsiveRow,
		Object.assign({}, p, { forwardedRef = forwardedRef })
	)
end)