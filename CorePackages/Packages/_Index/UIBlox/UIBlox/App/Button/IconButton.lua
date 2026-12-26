local App = script:FindFirstAncestor("App")
local parent = App.Parent
local core = parent.Core
local parent2 = parent.Parent

local t = require(parent2.t)
local Roact = require(parent2.Roact)
local Cryo = require(parent2.Cryo)

local Interactable = require(core.Control.Interactable)

local ControlState = require(core.Control.Enum.ControlState)
local getContentStyle = require(core.Button.getContentStyle)
local getIconSize = require(App.ImageSet.getIconSize)
local bindingValidator = require(core.Utility.bindingValidator)
local validateImage = require(core.ImageSet.Validator.validateImage)
local validateColorInfo = require(core.Style.Validator.validateColorInfo)

local withStyle = require(core.Style.withStyle)
local HoverButtonBackground = require(core.Button.HoverButtonBackground)
local ImageSetComponent = require(core.ImageSet.ImageSetComponent)
local IconSize = require(App.ImageSet.Enum.IconSize)

local RoactGamepad = require(parent2.RoactGamepad)
local Focusable = RoactGamepad.Focusable
local isCallable = require(parent.Utility.isCallable)
local useCursor = require(parent.App.SelectionCursor.useCursor)

local udim = UDim.new(0, 8)

local IconButton = Roact.PureComponent:extend("IconButton")

IconButton.validateProps = t.strictInterface({
	onStateChanged = t.optional(isCallable),

	isDisabled = t.optional(t.boolean),

	colorStyleDefault = t.optional(t.string),

	colorStyleHover = t.optional(t.string),

	colorDefault = t.optional(validateColorInfo),

	colorHover = t.optional(validateColorInfo),

	userInteractionEnabled = t.optional(t.boolean),

	onActivated = t.optional(isCallable),

	onAbsolutePositionChanged = t.optional(isCallable),

	anchorPoint = t.optional(t.Vector2),

	layoutOrder = t.optional(t.number),

	position = t.optional(t.union(t.UDim2, t.table)),

	size = t.optional(t.union(t.UDim2, t.table)),

	icon = t.optional(validateImage),

	iconSize = t.optional(IconSize.isEnumValue),

	iconColor3 = t.optional(t.Color3),

	iconTransparency = t.optional(t.union(t.number, bindingValidator(t.number))),

	showBackground = t.optional(t.boolean),

	backgroundColor = t.optional(validateColorInfo),

	backgroundTransparency = t.optional(t.union(t.number, bindingValidator(t.number))),

	cursor = t.optional(t.table),

	[Roact.Children] = t.optional(t.table),

	debugControlState = t.optional(ControlState.isEnumValue),

	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	inputBindings = t.optional(t.table),
	buttonRef = t.optional(t.union(t.callback, t.table)),

	[Roact.Change.AbsoluteSize] = t.optional(t.callback),

	isRoactGamepadEnabled = t.optional(t.boolean),
})

IconButton.defaultProps = {
	anchorPoint = Vector2.new(0, 0),
	layoutOrder = 0,
	position = UDim2.new(0, 0, 0, 0),
	size = nil,
	icon = "",
	iconSize = IconSize.Medium,
	colorStyleDefault = "IconEmphasis",
	colorStyleHover = "IconEmphasis",
	iconColor3 = nil,
	iconTransparency = nil,
	showBackground = false,
	backgroundColor = nil,
	backgroundTransparency = nil,
	isDisabled = false,
	userInteractionEnabled = true,
	debugControlState = nil,
	isRoactGamepadEnabled = true,
}

function IconButton:init()
	self:setState({ controlState = ControlState.Initialize })

	function self.onStateChanged(p, controlState)
		self:setState({ controlState = controlState })
		if self.props.onStateChanged then
			self.props.onStateChanged(p, controlState)
		end
	end

	local byIconSize = {
		[IconSize.Small] = 1,
		[IconSize.Medium] = 2,
		[IconSize.Large] = 3,
		[IconSize.XLarge] = 4,
		[IconSize.XXLarge] = 5,
	}
	function self.getSize(iconSize)
		if self.props.size then
			return self.props.size
		end

		local propsIconSize = self.props.iconSize
		local sum = iconSize + 4 * byIconSize[propsIconSize]
		return UDim2.fromOffset(sum, sum)
	end
end

function IconButton:render()
	return withStyle(function(p)
		return self:renderWithProviders(p, nil, nil)
	end)
end

function IconButton:renderWithProviders(p, _, _)
	local iconSize = getIconSize(self.props.iconSize, p)
	local size = self.getSize(iconSize)
	local showBackground = self.props.showBackground
	local debugControlState = self.props.debugControlState or self.state.controlState

	local v = {
		[ControlState.Default] = self.props.colorStyleDefault,
		[ControlState.Hover] = self.props.colorStyleHover,
	}

	local contentStyle = getContentStyle(v, debugControlState, p)

	local v2
	if self.props.backgroundColor == nil then
		v2 = p.Theme.UIMuted
	else
		v2 = self.props.backgroundColor
	end

	return Roact.createElement(if self.props.isRoactGamepadEnabled then Focusable[Interactable] else Interactable, {
		AnchorPoint = self.props.anchorPoint,
		LayoutOrder = self.props.layoutOrder,
		Position = self.props.position,
		Size = size,
		isDisabled = self.props.isDisabled,
		onStateChanged = self.onStateChanged,
		userInteractionEnabled = self.props.userInteractionEnabled,
		BackgroundTransparency = 1,
		AutoButtonColor = false,

		[Roact.Change.AbsoluteSize] = self.props[Roact.Change.AbsoluteSize],
		[Roact.Change.AbsolutePosition] = self.props.onAbsolutePositionChanged,
		[Roact.Event.Activated] = self.props.onActivated,

		[Roact.Ref] = self.props.buttonRef,
		NextSelectionLeft = self.props.NextSelectionLeft,
		NextSelectionRight = self.props.NextSelectionRight,
		NextSelectionUp = self.props.NextSelectionUp,
		NextSelectionDown = self.props.NextSelectionDown,
		inputBindings = if self.props.isRoactGamepadEnabled then self.props.inputBindings else nil,
		SelectionImageObject = self.props.cursor,
	}, {
		sizeConstraint = Roact.createElement("UISizeConstraint", {
			MinSize = Vector2.new(iconSize, iconSize),
		}),
		imageLabel = Roact.createElement(ImageSetComponent.Label, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(iconSize, iconSize),
			BackgroundTransparency = 1,
			Image = self.props.icon,
			ImageColor3 = self.props.iconColor3 or contentStyle.Color,
			ImageTransparency = self.props.iconTransparency or contentStyle.Transparency,
		}, self.props[Roact.Children]),
		hoverBackground = debugControlState == ControlState.Hover and Roact.createElement(HoverButtonBackground) or nil,
		background = showBackground and Roact.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = v2.Color,
			BackgroundTransparency = self.props.backgroundTransparency or v2.Transparency,
			ZIndex = 0,
		}, {
			corner = Roact.createElement("UICorner", { CornerRadius = udim }),
		}) or nil,
	})
end
local function IconButtonFunctionalWrapper(props)
	local cursor = useCursor(udim)
	return Roact.createElement(
		IconButton,
		Cryo.Dictionary.join(props, { cursor = cursor })
	)
end

local PureComponentIconButton = Roact.PureComponent:extend("IconButtonOuterWrapper")

PureComponentIconButton.validateProps = IconButton.validateProps

function PureComponentIconButton:render()
	return Roact.createElement(IconButtonFunctionalWrapper, self.props)
end

return PureComponentIconButton