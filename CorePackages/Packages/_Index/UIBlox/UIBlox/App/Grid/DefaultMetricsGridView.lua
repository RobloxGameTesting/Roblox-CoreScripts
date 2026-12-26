local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local Cryo = require(parent4.Cryo)
local t = require(parent4.t)

local GridView = require(parent.GridView)

local function validateWindowHeight(props)
	if props.windowHeight ~= nil and props.windowHeight > props.maxHeight then
		return false, ("windowHeight must be less than or equal to maxHeight\nmaxHeight: %f\nwindowHeight: %f"):format(
			props.maxHeight,
			props.windowHeight
		)
	end

	return true
end

local DefaultMetricsGridView = Roact.PureComponent:extend("DefaultMetricsGridView")

DefaultMetricsGridView.validateProps = t.strictInterface({
	getItemHeight = t.callback,

	getItemMetrics = t.callback,

	windowHeight = t.optional(t.numberMin(0)),

	renderItem = t.callback,

	itemPadding = t.Vector2,

	items = t.table,

	maxHeight = t.numberMin(0),

	LayoutOrder = t.optional(t.integer),

	onNumItemsPerRowChanged = t.optional(t.callback),

	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	frameRef = t.optional(t.table),
	restorePreviousChildFocus = t.optional(t.boolean),
	onFocusGained = t.optional(t.callback),

	defaultChildIndex = t.optional(t.numberMin(1)),

	isRoactGamepadEnabled = t.optional(t.boolean),
})

DefaultMetricsGridView.defaultProps = {
	maxHeight = math.huge,
	isRoactGamepadEnabled = true,
}

function DefaultMetricsGridView:init()
	self.isMounted = false

	self.state = { containerWidth = 0 }

	self.initialSizeCheckerRef = Roact.createRef()
end

function DefaultMetricsGridView:render()
	assert(validateWindowHeight(self.props))

	local itemMetrics = self.props.getItemMetrics(self.state.containerWidth, self.props.itemPadding.X)
	local itemHeight = self.props.getItemHeight(itemMetrics.itemWidth)

	local vector2 = Vector2.new(math.max(0, itemMetrics.itemWidth), math.max(0, itemHeight))

	return Roact.createElement(GridView, {
		renderItem = self.props.renderItem,
		windowHeight = self.props.windowHeight,
		maxHeight = self.props.maxHeight,
		itemSize = vector2,
		itemPadding = self.props.itemPadding,
		items = self.props.items,
		LayoutOrder = self.props.LayoutOrder,
		onNumItemsPerRowChanged = self.props.onNumItemsPerRowChanged,

		NextSelectionLeft = self.props.NextSelectionLeft,
		NextSelectionRight = self.props.NextSelectionRight,
		NextSelectionUp = self.props.NextSelectionUp,
		NextSelectionDown = self.props.NextSelectionDown,
		[Roact.Ref] = self.props.frameRef,

		defaultChildIndex = if self.props.isRoactGamepadEnabled then self.props.defaultChildIndex else nil,
		restorePreviousChildFocus =
			if self.props.isRoactGamepadEnabled then self.props.restorePreviousChildFocus else nil,

		onFocusGained = if self.props.isRoactGamepadEnabled then self.props.onFocusGained else nil,
		isRoactGamepadEnabled = self.props.isRoactGamepadEnabled,

		onWidthChanged = function(containerWidth)
			if self.isMounted then
				self:setState({ containerWidth = containerWidth })
			end
		end,
	})
end

function DefaultMetricsGridView:didMount()
	self.isMounted = true
end

function DefaultMetricsGridView:willUnmount()
	self.isMounted = false
end

return Roact.forwardRef(function(p, frameRef)
	return Roact.createElement(DefaultMetricsGridView, Cryo.Dictionary.join(p, { frameRef = frameRef }))
end)