local parent = script.Parent
local parent2 = parent.Parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local React = require(parent4.React)

local ReactUtils = require(parent4.ReactUtils)
local useProperties = ReactUtils.useProperties
local usePropertiesDeferred = ReactUtils.usePropertiesDeferred

local UIBloxConfig = require(parent3.UIBloxConfig)

local ResponsiveRow = require(parent3.Core.Layout.Responsive.ResponsiveRow)
local useResponsiveLayout = require(parent3.Core.Layout.Responsive.useResponsiveLayout)

local function useCellAbsoluteHeight(relativeHeight: UDim?, kind: string?)
	local responsiveLayout = useResponsiveLayout("columns", kind) or 1
	local responsiveLayout2 = useResponsiveLayout("gutter", kind) or 0
	local responsiveLayout3 = useResponsiveLayout("verticalGutter", kind) or responsiveLayout2
	local responsiveLayout4 = useResponsiveLayout("margin", kind) or 0
	local responsiveLayout5 = useResponsiveLayout("relativeHeight", kind)

	local v = relativeHeight or responsiveLayout5

	return React.useCallback(function(x: number)
		if v then
			local difference = (x - 2 * responsiveLayout4 + responsiveLayout2) / responsiveLayout - responsiveLayout2
			local sum = difference * v.Scale + v.Offset
			return math.max(sum, 0) + responsiveLayout3
		end
		return nil
	end, { responsiveLayout, responsiveLayout2, responsiveLayout3, responsiveLayout4, v })
end

local numberRange = NumberRange.new(0, 0)
local numberRange2 = if UIBloxConfig.responsiveGridDisplayLinesNonNil then numberRange else nil

local function ResponsiveGrid(props, p)
	local state, setState = React.useState(numberRange2)
	local cellAbsoluteHeight = useCellAbsoluteHeight(props.relativeHeight, props.kind)

	local callback = React.useCallback(function(p, p2)
		if props.absoluteWindowTop and props.absoluteWindowHeight then
			local result = cellAbsoluteHeight(p2.X)
			if result and result > 0 then
				local y = props.absoluteWindowTop - p.Y
				local min = math.floor(math.max(y, 0) / result) + 1
				local v = math.ceil(math.max(props.absoluteWindowHeight, 0) / result) + 1
				return setState(NumberRange.new(min, min + v - 1))
			end
		end
		return setState(numberRange2)
	end, { cellAbsoluteHeight, props.absoluteWindowTop, props.absoluteWindowHeight, setState })

	local fn = if props.enableDeferredRefPropEvents then usePropertiesDeferred else useProperties

	local ref = fn(p, callback, { "AbsolutePosition", "AbsoluteSize" })

	return React.createElement(ResponsiveRow, {
		kind = props.kind,
		layoutOrder = props.layoutOrder,
		scrollable = false,
		multiLine = true,
		displayLines = if props.absoluteWindowTop and props.absoluteWindowHeight then state else nil,
		relativeHeight = props.relativeHeight,
		data = props.data,
		getItem = props.getItem,
		getItemCount = props.getItemCount,
		renderItem = props.renderItem,
		keyExtractor = props.keyExtractor,
		getCellColspan = props.getCellColspan,
		getCellRowspan = props.getCellRowspan,
		getCellOrder = props.getCellOrder,
		ref = ref,
	})
end

return React.forwardRef(ResponsiveGrid)