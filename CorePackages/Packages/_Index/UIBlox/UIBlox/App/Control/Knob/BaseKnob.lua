local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)

local RoactGamepad = require(parent5.RoactGamepad)
local Images = require(parent3.ImageSet.Images)
local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)
local Interactable = require(parent4.Core.Control.Interactable)
local ControlState = require(parent4.Core.Control.Enum.ControlState)
local withStyle = require(parent4.Core.Style.withStyle)
local validateColorInfo = require(parent4.Core.Style.Validator.validateColorInfo)
local BaseKnob = Roact.Component:extend("BaseKnob")

local dict = {
	[ControlState.Default] = {
		Color = Color3.fromRGB(0, 0, 0),
		Transparency = 0.7,
	},
	[ControlState.Hover] = {
		Color = Color3.fromRGB(0, 0, 0),
		Transparency = 0.5,
	},
}

local sizes = {
	[ControlState.Default] = UDim2.fromOffset(48, 48),
	[ControlState.Hover] = UDim2.fromOffset(48, 48),
	[ControlState.Pressed] = UDim2.fromOffset(0, 0),
	[ControlState.Disabled] = UDim2.fromOffset(0, 0),
	[ControlState.Selected] = UDim2.fromOffset(52, 52),
	[ControlState.SelectedPressed] = UDim2.fromOffset(42, 42),
}

local keys = {
	[ControlState.Default] = "component_assets/dropshadow_28",
	[ControlState.Hover] = "component_assets/dropshadow_28",
	[ControlState.Selected] = "component_assets/circle_52_stroke_3",
	[ControlState.SelectedPressed] = "component_assets/circle_42_stroke_3",
}

BaseKnob.validateProps = t.interface({
	onStateChanged = t.optional(t.callback),

	isDisabled = t.optional(t.boolean),

	userInteractionEnabled = t.optional(t.boolean),

	onActivated = t.optional(t.callback),

	anchorPoint = t.optional(t.Vector2),

	layoutOrder = t.optional(t.number),

	position = t.optional(t.UDim2),

	colorMap = t.strictInterface({
		[ControlState.Default] = validateColorInfo,
		[ControlState.Hover] = validateColorInfo,
		[ControlState.Pressed] = validateColorInfo,
		[ControlState.Disabled] = validateColorInfo,
		[ControlState.Selected] = validateColorInfo,
		[ControlState.SelectedPressed] = validateColorInfo,
	}),

	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	controlRef = t.optional(t.table),

	isRoactGamepadEnabled = t.optional(t.boolean),
})

BaseKnob.defaultProps = {
	anchorPoint = Vector2.new(0.5, 0.5),
	userInteractionEnabled = true,
	isDisabled = false,
	isRoactGamepadEnabled = true,
}

function BaseKnob:init()
	self:setState({ controlState = ControlState.Initialize })

	function self.onStateChanged(p, controlState)
		self:setState({ controlState = controlState })
		if self.props.onStateChanged then
			self.props.onStateChanged(p, controlState)
		end
	end
end

function BaseKnob:render()
	return withStyle(function(p)
		local color = self.props.colorMap[self.state.controlState] or self.props.colorMap[ControlState.Default]
		local size = sizes[self.state.controlState] or sizes[ControlState.Default]
		local key = keys[self.state.controlState] or keys[ControlState.Default]
		local isSelected = self.state.controlState == ControlState.Selected
			or self.state.controlState == ControlState.SelectedPressed
		local v = dict[self.state.controlState] or dict[ControlState.Default]
		if isSelected then
			v = p.Theme.SelectionCursor
		end

		return Roact.createElement("Frame", {
			AnchorPoint = self.props.anchorPoint,
			LayoutOrder = self.props.layoutOrder,
			Position = self.props.position,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(28, 28),
		}, {
			KnobShadow = Roact.createElement(ImageSetComponent.Label, {
				Size = size,
				Position = UDim2.new(0.5, 0, 0.5, if not isSelected then 2 else 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Image = Images[key],
				ImageColor3 = v.Color,
				ImageTransparency = v.Transparency,
				Active = true,
				BackgroundTransparency = 1,
			}),
			KnobButton = Roact.createElement(
				if self.props.isRoactGamepadEnabled then RoactGamepad.Focusable[Interactable] else Interactable,
				{
					Size = UDim2.fromScale(1, 1),
					isDisabled = self.props.isDisabled,
					onStateChanged = self.onStateChanged,
					userInteractionEnabled = self.props.userInteractionEnabled,
					BackgroundTransparency = 1,
					Image = Images["component_assets/circle_29"],
					ImageColor3 = color.Color,
					ImageTransparency = color.Transparency,
					[Roact.Ref] = self.props.forwardedRef,
					[Roact.Event.Activated] = self.props.onActivated,
					NextSelectionLeft = self.props.NextSelectionLeft,
					NextSelectionRight = self.props.NextSelectionRight,
					NextSelectionUp = self.props.NextSelectionUp,
					NextSelectionDown = self.props.NextSelectionDown,
				}
			),
		})
	end)
end

return BaseKnob