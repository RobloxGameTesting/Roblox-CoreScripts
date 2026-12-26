local Package = script.Parent.Parent.Parent.Parent
local UIBlox = Package.UIBlox

local Roact = require(Package.Roact)
local RoactGamepad = require(Package.RoactGamepad)
local t = require(Package.t)
local RadioButton = require(script.Parent.RadioButton)
local Cryo = require(Package.Cryo)

local useCursorByType = require(UIBlox.App.SelectionCursor.useCursorByType)
local CursorType = require(UIBlox.App.SelectionCursor.CursorType)

local RadioButtonList = Roact.PureComponent:extend("RadioButtonList")

local strictInterface = t.strictInterface({
	label = t.string,
	isDisabled = t.optional(t.boolean),
})

RadioButtonList.validateProps = t.strictInterface({
	radioButtons = t.array(t.union(t.string, strictInterface)),

	onActivated = t.callback,

	elementSize = t.UDim2,

	initialValue = t.optional(t.number),

	currentValue = t.optional(t.number),

	layoutOrder = t.optional(t.number),
	padding = t.optional(t.UDim),
	automaticSize = t.optional(t.boolean),

	cursor = t.table,

	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	forwardRef = t.optional(t.table),

	isRoactGamepadEnabled = t.optional(t.boolean),
})

RadioButtonList.defaultProps = { isRoactGamepadEnabled = true }

function RadioButtonList:init()
	self.state = {
		currentValue = self.props.initialValue or 0,
	}

	local disabledIndices = {}
	for i, radioButton in ipairs(self.props.radioButtons) do
		disabledIndices[i] = type(radioButton) == "table" and radioButton.isDisabled or false
	end
	self.state.disabledIndices = disabledIndices

	function self.doLogic(currentValue)
		if self.state.disabledIndices[currentValue] then
			return
		end
		self:setState({ currentValue = currentValue })
		self.props.onActivated(currentValue)
	end

	self.gamepadRefs = self.props.isRoactGamepadEnabled and RoactGamepad.createRefCache() or {}
end

function RadioButtonList:renderWithProviders(_, selectionImageObject)
	local children = {
		layout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = self.props.padding,
		}),
	}
	for currentValue, radioButton in ipairs(self.props.radioButtons) do
		if not self.props.isRoactGamepadEnabled then
			self.gamepadRefs[currentValue] = self.gamepadRefs[currentValue] or Roact.createRef()
		end

		children["RadioButton" .. currentValue] = Roact.createElement(
			if self.props.isRoactGamepadEnabled then RoactGamepad.Focusable[RadioButton] else RadioButton,
			{
				text = type(radioButton) == "table" and radioButton.label or radioButton,
				isSelected = if self.props.currentValue ~= nil
					then currentValue == self.props.currentValue
					else currentValue == self.state.currentValue,
				isDisabled = self.state.disabledIndices[currentValue],
				onActivated = self.doLogic,
				size = self.props.elementSize,
				layoutOrder = currentValue,
				id = currentValue,
				isRoactGamepadEnabled = self.props.isRoactGamepadEnabled,
				[Roact.Ref] = self.gamepadRefs[currentValue],
				NextSelectionUp = currentValue > 1 and self.gamepadRefs[currentValue - 1] or nil,
				NextSelectionDown = currentValue < #self.props.radioButtons and self.gamepadRefs[currentValue + 1]
					or nil,
				SelectionImageObject = selectionImageObject,
				inputBindings = if self.props.isRoactGamepadEnabled
					then {
						OnActivatedButton = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonA, function()
							self.doLogic(currentValue)
						end),
					}
					else nil,
			}
		)
	end

	return Roact.createElement(if self.props.isRoactGamepadEnabled then RoactGamepad.Focusable.Frame else "Frame", {
		Size = if self.props.automaticSize then UDim2.fromScale(1, 0) else UDim2.fromScale(1, 1),
		AutomaticSize = if self.props.automaticSize then Enum.AutomaticSize.Y else nil,
		BackgroundTransparency = 1,
		LayoutOrder = self.props.layoutOrder,
		[Roact.Ref] = self.props.forwardRef,
		NextSelectionLeft = self.props.NextSelectionLeft,
		NextSelectionRight = self.props.NextSelectionRight,
		NextSelectionDown = self.props.NextSelectionDown,
		NextSelectionUp = self.props.NextSelectionUp,
	}, children)
end

function RadioButtonList:render()
	return self:renderWithProviders(nil, self.props.cursor)
end

return Roact.forwardRef(function(p, forwardRef)
	local cursor = useCursorByType(CursorType.RoundedRect)
	return Roact.createElement(
		RadioButtonList,
		Cryo.Dictionary.join(p, {
			forwardRef = forwardRef,
			cursor = cursor,
		})
	)
end)