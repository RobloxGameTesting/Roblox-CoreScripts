local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local core = parent3.Core
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local React = require(parent4.React)
local t = require(parent4.t)
local Cryo = require(parent4.Cryo)

local Images = require(parent2.ImageSet.Images)
local useCursor = require(parent2.SelectionCursor.useCursor)

local ControlState = require(core.Control.Enum.ControlState)
local GenericButton = require(core.Button.GenericButton)
local validateImage = require(core.ImageSet.Validator.validateImage)
local withStyle = require(core.Style.withStyle)

local ComboButton = Roact.PureComponent:extend("ComboButton")

local udim = UDim.new(0, 8)

local buttonStateColorMap = {
	[ControlState.Default] = "ContextualPrimaryDefault",
	[ControlState.Hover] = "ContextualPrimaryOnHover",
}

local contentStateColorMap = { [ControlState.Default] = "ContextualPrimaryContent" }

ComboButton.validateProps = t.strictInterface({
	button = t.strictInterface({
		icon = t.optional(validateImage),

		text = t.optional(t.string),

		isDisabled = t.optional(t.boolean),

		onActivated = t.callback,
	}),
	overflow = t.strictInterface({
		icon = t.optional(validateImage),

		isDisabled = t.optional(t.boolean),

		onActivated = t.callback,
	}),

	position = t.optional(t.UDim2),

	size = t.optional(t.UDim2),

	layoutOrder = t.optional(t.number),

	cursor = t.optional(t.table),

	testId = t.optional(t.string),
})

ComboButton.defaultProps = {
	size = UDim2.fromScale(1, 1),
	testId = "--uiblox-combo-button",
}

function ComboButton:init()
	self:setState({ buttonControlState = ControlState.Initialize, overflowControlState = ControlState.Initialize })

	function self.onButtonStateChanged(_, buttonControlState)
		self:setState({ buttonControlState = buttonControlState })
	end

	function self.onOverflowStateChanged(_, overflowControlState)
		self:setState({ overflowControlState = overflowControlState })
	end
end

function ComboButton:render()
	return withStyle(function(p)
		return self:renderWithProviders(p, nil, nil)
	end)
end

function ComboButton:renderWithProviders(_, _, _)
	local size = self.props.size
	local udim = UDim2.new(1, -40, 1, 0)
	local udim_2 = UDim2.new(0, 39, 1, 0)

	return Roact.createElement("Frame", {
		LayoutOrder = self.props.layoutOrder,
		Position = self.props.position,
		Size = size,
		BackgroundTransparency = 1,
		[React.Tag] = if self.props.testId then `data-testid={self.props.testId}` else nil,
	}, {
		Button = Roact.createElement(GenericButton, {
			Position = UDim2.fromScale(0, 0),
			Size = udim,
			buttonImage = Images["component_assets/bulletLeft_17"],
			buttonStateColorMap = buttonStateColorMap,
			contentStateColorMap = contentStateColorMap,
			hoverImage = Images["component_assets/bulletLeft_17"],
			icon = self.props.button.icon,
			isDisabled = self.props.button.isDisabled,
			isHoverBackgroundEnabled = true,
			onActivated = self.props.button.onActivated,
			onStateChanged = self.onButtonStateChanged,
			SelectionImageObject = self.props.cursor,
			text = self.props.button.text,
			ZIndex = 0,
		}),

		Overflow = Roact.createElement(GenericButton, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = udim_2,
			ZIndex = 0,
			buttonImage = Images["component_assets/bulletRight_17"],
			buttonStateColorMap = buttonStateColorMap,
			contentStateColorMap = contentStateColorMap,
			hoverImage = Images["component_assets/bulletRight_17"],
			icon = self.props.overflow.icon or Images["icons/actions/truncationExpand"],
			isDisabled = self.props.overflow.isDisabled,
			isHoverBackgroundEnabled = true,
			onActivated = self.props.overflow.onActivated,
			onStateChanged = self.onOverflowStateChanged,
			SelectionImageObject = self.props.cursor,
		}),
	})
end
function ComboButtonFunctionalWrapper(props)
	local cursor = useCursor(udim)
	return Roact.createElement(
		ComboButton,
		Cryo.Dictionary.join(props, { cursor = cursor })
	)
end

local PureComponentComboButton = Roact.PureComponent:extend("ComboButtonOuterWrapper")

PureComponentComboButton.validateProps = ComboButton.validateProps

function PureComponentComboButton:render()
	return Roact.createElement(ComboButtonFunctionalWrapper, self.props)
end

return PureComponentComboButton