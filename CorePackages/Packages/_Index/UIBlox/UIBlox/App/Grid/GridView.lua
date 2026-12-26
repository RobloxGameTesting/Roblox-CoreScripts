local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local RoactGamepad = require(parent4.RoactGamepad)
local isCallable = require(parent3.Utility.isCallable)
local UIBloxConfig = require(parent3.UIBloxConfig)

local Roact = require(parent4.Roact)
local Cryo = require(parent4.Cryo)
local t = require(parent4.t)

local isPositiveVector2 = require(parent3.Utility.isPositiveVector2)

local GridView = Roact.PureComponent:extend("GridView")

GridView.validateProps = t.strictInterface({
	renderItem = isCallable,
	itemSize = isPositiveVector2,
	itemPadding = t.Vector2,

	items = t.table,

	maxHeight = t.numberMin(0),

	windowHeight = t.optional(t.numberMin(0)),

	LayoutOrder = t.optional(t.integer),

	onWidthChanged = t.optional(isCallable),

	onNumItemsPerRowChanged = t.optional(isCallable),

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

function GridView:itemsAreVisible()
	return self.state.isInDataModel and self.state.containerWidth ~= 0 and self.props.itemSize.X ~= 0
end

GridView.defaultProps = {
	maxHeight = math.huge,
	restorePreviousChildFocus = true,
	isRoactGamepadEnabled = true,
}

function GridView:init()
	self.currentItemsPerRow = -1
	self.frameRef = Roact.createRef()
	self.isMounted = false

	self.state = {
		containerWidth = 0,
		containerYPosition = 0,
		isInDataModel = false,
	}

	self.focusableRefs = self.props.isRoactGamepadEnabled and RoactGamepad.createRefCache() or {}

	function self.onAncestryChanged(instance)
		if instance:IsDescendantOf(game) then
			self:setState(function(p)
				if not p.isInDataModel or p.containerWidth ~= instance.AbsoluteSize.X then
					return {
						isInDataModel = true,
						containerWidth = instance.AbsoluteSize.X,
					}
				end
				return nil
			end)
		end
	end
end

function GridView:render()
	local items = self.props.items
	local len = #items

	local itemSize = self.props.itemSize
	local itemPadding = self.props.itemPadding
	local maxHeight = self.props.maxHeight
	local containerWidth = self.state.containerWidth
	local containerYPosition = self.state.containerYPosition
	local defaultChildIndex = self.props.defaultChildIndex
	local onNumItemsPerRowChanged = self.props.onNumItemsPerRowChanged
	local start = 1
	local limit = len
	local children = {}
	local xOffset = 0
	local yOffset = 0

	local x = math.max(1, itemSize.X + itemPadding.X)
	local y = math.max(1, itemSize.Y + itemPadding.Y)
	local currentItemsPerRow = math.floor((containerWidth + itemPadding.X) / x)
	local rounded = math.floor((maxHeight + itemPadding.Y) / y)

	if currentItemsPerRow ~= self.currentItemsPerRow then
		self.currentItemsPerRow = currentItemsPerRow
		if onNumItemsPerRowChanged then
			onNumItemsPerRowChanged(currentItemsPerRow)
		end
	end

	local rounded2 = math.ceil(len / currentItemsPerRow)
	local min = math.min(rounded, rounded2)
	local yOffset2 = min * itemSize.Y + math.max(min - 1, 0) * itemPadding.Y

	if self.props.windowHeight ~= nil then
		local v = math.floor((self.props.windowHeight + itemPadding.Y) / (itemSize.Y + itemPadding.Y)) + 2

		local rounded3 = math.floor((containerYPosition + itemPadding.Y) / (itemSize.Y + itemPadding.Y))

		local v2 = math.min(min, rounded3 + v) + 1

		start = math.max(1, rounded3 * currentItemsPerRow + 1)
		limit = math.min(len, v2 * currentItemsPerRow)

		yOffset = rounded3 * itemSize.Y + rounded3 * itemPadding.Y
	end

	local function getItemIndexRef(p, p2) -- 4 equivalent calls inferred from this helper
		local flag = p > 0 and p2 > 0 and p2 <= currentItemsPerRow
		local v = 1 + ((p - 1) * currentItemsPerRow + (p2 - 1))
		return start <= v and limit >= v and flag and self.focusableRefs[v] or nil
	end

	local function renderItem(key)
		local row = math.floor((key - 1) / currentItemsPerRow) + 1
		local column = 1 + (key - 1) % currentItemsPerRow

		local itemsAreVisible = self:itemsAreVisible()

		if not self.props.isRoactGamepadEnabled then
			self.focusableRefs[key] = self.focusableRefs[key] or Roact.createRef()
		end

		return Roact.createElement(if self.props.isRoactGamepadEnabled then RoactGamepad.Focusable.Frame else "Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, xOffset, 0, yOffset),
			Size = UDim2.new(0, itemSize.X, 0, itemSize.Y),
			NextSelectionLeft = getItemIndexRef(row, column - 1), -- inferred equivalent call
			NextSelectionRight = getItemIndexRef(row, column + 1), -- inferred equivalent call
			NextSelectionUp = getItemIndexRef(row - 1, column), -- inferred equivalent call
			NextSelectionDown = getItemIndexRef(row + 1, column), -- inferred equivalent call
			[Roact.Ref] = self.focusableRefs[key],
			onFocusGained = if self.props.isRoactGamepadEnabled then self.props.onFocusGained else nil,
		}, {
			Content = itemsAreVisible and self.props.renderItem(
				items[key],
				key,
				if UIBloxConfig.passRowAndColumnDataToItemInGridView then { row = row, column = column } else nil
			),
		})
	end

	if maxHeight > yOffset2 then
		local flag = false
		local v = defaultChildIndex and defaultChildIndex <= len

		for i = start, limit do
			if i == defaultChildIndex then
				flag = true
			end
			local text = tostring(i)
			children[text] = renderItem(i)

			xOffset = math.floor(xOffset + itemSize.X + itemPadding.X)

			if containerWidth < xOffset + itemSize.X and i < limit then
				xOffset = 0
				yOffset = yOffset + itemPadding.Y + itemSize.Y
			end
		end

		if v and not flag then
			xOffset = (defaultChildIndex - 1) % currentItemsPerRow * (itemSize.X + itemPadding.X)
			yOffset = math.floor((defaultChildIndex - 1) / currentItemsPerRow) * (itemPadding.Y + itemSize.Y)
			children[tostring(defaultChildIndex)] = renderItem(defaultChildIndex)
		end
	end

	return Roact.createElement(
		if self.props.isRoactGamepadEnabled then RoactGamepad.Focusable.Frame else "Frame",
		{
			BackgroundTransparency = 1,
			LayoutOrder = self.props.LayoutOrder,
			Size = UDim2.new(1, 0, 0, yOffset2),
			[Roact.Change.AbsolutePosition] = self.props.windowHeight ~= nil and function(guiObject)
				if self.isMounted then
					self:setState({
						containerYPosition = -math.min(0, guiObject.AbsolutePosition.Y),
					})
				end
			end or nil,
			[Roact.Change.AbsoluteSize] = function(guiObject)
				if self.isMounted then
					if self.state.isInDataModel then
						self:setState({ containerWidth = guiObject.AbsoluteSize.X })
					end

					if self.props.onWidthChanged ~= nil then
						self.props.onWidthChanged(guiObject.AbsoluteSize.X)
					end
				end
			end,
			[Roact.Event.AncestryChanged] = self.onAncestryChanged,
			[Roact.Ref] = self.props.frameRef or self.frameRef,
			NextSelectionLeft = self.props.NextSelectionLeft,
			NextSelectionRight = self.props.NextSelectionRight,
			NextSelectionUp = self.props.NextSelectionUp,
			NextSelectionDown = self.props.NextSelectionDown,
			defaultChild = if self.props.isRoactGamepadEnabled and defaultChildIndex
				then self.focusableRefs[defaultChildIndex]
				else nil,

			restorePreviousChildFocus =
				if self.props.isRoactGamepadEnabled then self.props.restorePreviousChildFocus else nil,
		},
		children
	)
end

function GridView:didMount()
	self.isMounted = true

	local frameRef = self.props.frameRef or self.frameRef

	if frameRef:getValue() and frameRef:getValue().AbsoluteSize.X ~= 0 then
		if frameRef:getValue():IsDescendantOf(game) then
			self:setState(function(_)
				if frameRef:getValue() then
					return {
						isInDataModel = true,
						containerWidth = frameRef:getValue().AbsoluteSize.X,
					}
				end
				return nil
			end)
		end

		if self.props.onWidthChanged ~= nil then
			delay(0, function()
				if frameRef:getValue() then
					self.props.onWidthChanged(frameRef:getValue().AbsoluteSize.X)
				end
			end)
		end
	end
end

function GridView:willUnmount()
	self.isMounted = false
end

return Roact.forwardRef(function(p, frameRef)
	return Roact.createElement(GridView, Cryo.Dictionary.join(p, { frameRef = frameRef }))
end)