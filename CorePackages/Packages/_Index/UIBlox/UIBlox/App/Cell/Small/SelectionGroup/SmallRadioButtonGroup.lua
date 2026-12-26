local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local parent6 = parent5.Parent

local Roact = require(parent6.Roact)
local Cryo = require(parent6.Cryo)
local RoactGamepad = require(parent6.RoactGamepad)
local t = require(parent6.t)

local CursorType = require(parent4.SelectionCursor.CursorType)
local useCursorByType = require(parent4.SelectionCursor.useCursorByType)

local SmallRadioButtonCell = require(parent5.App.Cell.Small.SelectionGroup.SmallRadioButtonCell)

local SmallRadioButtonGroup = Roact.PureComponent:extend("SmallRadioButtonGroup")

local strictInterface = t.strictInterface({
	text = t.string,
	id = t.string,

	isDisabled = t.optional(t.boolean),
})

SmallRadioButtonGroup.validateProps = t.strictInterface({
	items = t.optional(t.array(t.tuple(strictInterface))),

	selectedValue = t.optional(t.string),

	cursor = t.optional(t.table),

	onActivated = t.callback,

	layoutOrder = t.optional(t.number),

	useDefaultControlState = t.optional(t.boolean),

	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	frameRef = t.optional(t.table),

	isRoactGamepadEnabled = t.optional(t.boolean),
})

SmallRadioButtonGroup.defaultProps = {
	selectedValue = nil,
	isRoactGamepadEnabled = true,
}

function SmallRadioButtonGroup:init()
	self.gamepadRefs = self.props.isRoactGamepadEnabled and RoactGamepad.createRefCache() or {}
end

function SmallRadioButtonGroup:renderButtonCell(data, layoutOrder, isRoactGamepadEnabled)
	return Roact.createElement(
		if isRoactGamepadEnabled then RoactGamepad.Focusable[SmallRadioButtonCell] else SmallRadioButtonCell,
		{
			id = data.id,
			text = data.text,
			onActivated = self.props.onActivated,
			isSelected = self.props.selectedValue == data.id,
			isDisabled = data.isDisabled,
			layoutOrder = layoutOrder,
			useDefaultControlState = self.props.useDefaultControlState,

			[Roact.Ref] = self.gamepadRefs[layoutOrder],
			NextSelectionUp = layoutOrder > 1 and self.gamepadRefs[layoutOrder - 1] or nil,
			NextSelectionDown = layoutOrder < #self.props.items and self.gamepadRefs[layoutOrder + 1] or nil,
			SelectionImageObject = self.props.cursor,
		}
	)
end

function SmallRadioButtonGroup:render()
	assert(self.validateProps(self.props))

	local buttonCells = {
		layout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 1),
		}),
	}
	local isRoactGamepadEnabled = self.props.isRoactGamepadEnabled
	for i, item in ipairs(self.props.items) do
		if not isRoactGamepadEnabled then
			self.gamepadRefs[i] = self.gamepadRefs[i] or Roact.createRef()
		end
		buttonCells["smallRadioButtonCell" .. item.id] = self:renderButtonCell(item, i, isRoactGamepadEnabled)
	end

	local hasItems = isRoactGamepadEnabled and self.props.items and #self.props.items > 0
	return Roact.createElement(if hasItems then RoactGamepad.Focusable.Frame else "Frame", {
		defaultChild = if hasItems then self.gamepadRefs[1] else nil,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		LayoutOrder = self.props.layoutOrder,
		NextSelectionLeft = self.props.NextSelectionLeft,
		NextSelectionRight = self.props.NextSelectionRight,
		NextSelectionDown = self.props.NextSelectionDown,
		NextSelectionUp = self.props.NextSelectionUp,
		[Roact.Ref] = self.props.frameRef,
	}, buttonCells)
end

return Roact.forwardRef(function(p, frameRef)
	local cursor = useCursorByType(CursorType.SelectionCell)
	return Roact.createElement(SmallRadioButtonGroup, Cryo.Dictionary.join(p, { frameRef = frameRef, cursor = cursor }))
end)