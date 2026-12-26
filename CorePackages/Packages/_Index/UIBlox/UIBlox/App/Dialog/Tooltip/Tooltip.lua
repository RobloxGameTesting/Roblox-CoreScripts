local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)
local withStyle = require(parent4.Core.Style.withStyle)

local TooltipContainer = require(parent.TooltipContainer)

local TooltipOrientation = require(parent.Enum.TooltipOrientation)

local Tooltip = Roact.PureComponent:extend("Tooltip")

Tooltip.validateProps = t.strictInterface({
	triggerPosition = t.Vector2,

	triggerSize = t.Vector2,

	bodyText = t.string,

	headerText = t.optional(t.string),

	backgroundColor = t.optional(t.Color3),

	backgroundTransparency = t.optional(t.number),

	onDismiss = t.optional(t.callback),

	onClose = t.optional(t.callback),

	screenSize = t.optional(t.Vector2),

	position = t.optional(t.UDim2),

	orientation = t.optional(TooltipOrientation.isEnumValue),

	triggerOnHover = t.optional(t.boolean),

	forceClickTriggerPoint = t.optional(t.boolean),

	isDirectChild = t.optional(t.boolean),

	minContentWidth = t.optional(t.number),
})

Tooltip.defaultProps = {
	screenSize = Vector2.new(10000, 10000),
	orientation = TooltipOrientation.Bottom,
	triggerOnHover = false,
	forceClickTriggerPoint = false,
	isDirectChild = false,
}

function Tooltip:init()
	function self.onDismissDefault()
		if self.props.forceClickTriggerPoint or self.props.triggerOnHover then
			return
		end
		if self.props.onDismiss then
			self.props.onDismiss()
		end
	end
end

function Tooltip:render()
	local forceClickTriggerPoint = self.props.forceClickTriggerPoint or self.props.triggerOnHover
	local isDirectChild = self.props.isDirectChild
	return withStyle(function(p)
		local theme = p.Theme

		local children = {
			Background = not self.props.forceClickTriggerPoint and Roact.createElement("TextButton", {
				ZIndex = 0,
				AutoButtonColor = false,
				BackgroundColor3 = theme.Overlay.Color,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = isDirectChild
					and UDim2.fromOffset(-self.props.triggerPosition.X, -self.props.triggerPosition.Y)
					or UDim2.fromOffset(0, 0),
				Size = UDim2.fromOffset(self.props.screenSize.X, self.props.screenSize.Y),
				Text = "",
				[Roact.Event.Activated] = self.onDismissDefault,
				[Roact.Event.TouchSwipe] = self.onDismissDefault,
				[Roact.Event.MouseWheelForward] = self.onDismissDefault,
				[Roact.Event.MouseWheelBackward] = self.onDismissDefault,
			}),
			TriggerPointMask = forceClickTriggerPoint and Roact.createElement("TextButton", {
				Text = "",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Selectable = false,
				Size = UDim2.fromOffset(self.props.triggerSize.X, self.props.triggerSize.Y),
				Position = isDirectChild and UDim2.fromOffset(0, 0)
					or UDim2.fromOffset(self.props.triggerPosition.X, self.props.triggerPosition.Y),
				[Roact.Event.Activated] = self.props.onDismiss,
			}),
			TooltipContainer = Roact.createElement(TooltipContainer, {
				triggerPosition = self.props.triggerPosition,
				triggerSize = self.props.triggerSize,
				bodyText = self.props.bodyText,
				headerText = self.props.headerText,
				screenSize = self.props.screenSize,
				position = self.props.position,
				orientation = self.props.orientation,
				isDirectChild = isDirectChild,
			}),
		}

		return isDirectChild and Roact.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, children) or Roact.createFragment(children)
	end)
end

return Tooltip