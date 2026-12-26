local GuiService = game:GetService("GuiService")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local t = require(parent4.t)
local Otter = require(parent4.Otter)

local withStyle = require(parent3.Core.Style.withStyle)
local validateColorInfo = require(parent3.Core.Style.Validator.validateColorInfo)

local BaseMenu = require(script.Parent.BaseMenu)
local MenuDirection = require(script.Parent.MenuDirection)
local validateButtonProps = require(script.Parent.validateButtonProps)
local validateMotorOptionProps = require(script.Parent.validateMotorOptionProps)

local motorOptions = {
	open = {
		targetValue = 1,
		springParams = {
			frequency = 4,
			dampingRatio = 1,
		},
	},

	close = {
		targetValue = 0,
		springParams = {
			frequency = 2.6,
			dampingRatio = 1,
		},
	},
}

local ContextualMenu = Roact.PureComponent:extend("ContextualMenu")

ContextualMenu.validateProps = t.strictInterface({
	buttonProps = validateButtonProps,
	zIndex = t.optional(t.integer),

	open = t.boolean,

	menuDirection = t.optional(MenuDirection.isEnumValue),

	openPositionY = t.UDim,

	closeBackgroundVisible = t.optional(t.boolean),

	screenSize = t.Vector2,
	stayOnActivated = t.optional(t.boolean),

	onDismiss = t.optional(t.callback),
	setFrameRef = t.optional(t.union(t.callback, t.table)),
	setFirstItemRef = t.optional(t.union(t.callback, t.table)),

	motorOverrideOptions = t.optional(t.strictInterface({
		motorCallback = t.callback,

		open = validateMotorOptionProps,
		close = validateMotorOptionProps,
	})),

	horizontalAlignment = t.optional(t.enum(Enum.HorizontalAlignment)),

	openPositionX = t.optional(t.UDim),

	contextMenuWidthOverride = t.optional(t.UDim),
	anchorPointOverride = t.optional(t.Vector2),

	topElementRounded = t.optional(t.boolean),

	bottomElementRounded = t.optional(t.boolean),

	isElementBackgroundVisible = t.optional(t.boolean),

	isElementDividerVisible = t.optional(t.boolean),

	elementHeight = t.optional(t.number),

	borderCornerRadius = t.optional(t.integer),

	background = t.optional(validateColorInfo),

	enableTokenOverride = t.optional(t.boolean),

	renderHeader = t.optional(t.callback),

	headerHeight = t.optional(t.number),

	showDropShadow = t.optional(t.boolean),

	isRoactGamepadEnabled = t.optional(t.boolean),
})

ContextualMenu.defaultProps = {
	menuDirection = MenuDirection.Up,
	zIndex = 2,
	closeBackgroundVisible = true,
	horizontalAlignment = Enum.HorizontalAlignment.Center,
	openPositionX = UDim.new(0, 0),
}

function ContextualMenu:init()
	self.wasDismissed = false

	self.positionPercentBinding, self.positionPercentBindingUpdate = Roact.createBinding(0)

	self.motor = Otter.createSingleMotor(0)
	self.motor:onStep(self.positionPercentBindingUpdate)
	self.motor:onComplete(function()
		if self.wasDismissed then
			self.wasDismissed = false
			if self.props.onDismiss then
				self.props.onDismiss()
			end
		end
	end)
	self.motorType = Otter.spring
	self.motorOptions = motorOptions
	if self.props.motorOverrideOptions then
		self.motorType = self.props.motorOverrideOptions.motorCallback
		self.motorOptions = self.props.motorOverrideOptions
	end

	self.state = {
		absoluteSize = Vector2.new(0, 0),
		absolutePosition = Vector2.new(0, 0),
	}

	self.visibleBinding = self.positionPercentBinding:map(function(value)
		return value ~= 0
	end)
end

function ContextualMenu:render()
	return withStyle(function(p)
		local x = 0.5
		local width = UDim.new(1, -24)
		local udim = UDim.new(0, 0)
		local flag = self.state.absoluteSize.X > 640
		if flag then
			width = UDim.new(0, 300)
			udim = self.props.openPositionX

			if self.props.horizontalAlignment == Enum.HorizontalAlignment.Left then
				x = 0
			elseif self.props.horizontalAlignment == Enum.HorizontalAlignment.Right then
				x = 1
			end
		end

		local y = 0
		if self.props.menuDirection == MenuDirection.Up then
			y = 1
		end

		local transparency = p.Theme.Overlay.Transparency
		if not self.props.closeBackgroundVisible then
			transparency = 1
		end

		width = self.props.contextMenuWidthOverride or width
		local anchorPointOverride = self.props.anchorPointOverride or Vector2.new(x, y)

		local guiInset = GuiService:GetGuiInset()
		local position = self.state.absolutePosition + guiInset

		return Roact.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = self.visibleBinding,
			ZIndex = self.props.zIndex,

			[Roact.Change.AbsoluteSize] = function(guiObject)
				self:setState({ absoluteSize = guiObject.AbsoluteSize })
			end,

			[Roact.Change.AbsolutePosition] = function(guiObject)
				self:setState({ absolutePosition = guiObject.AbsolutePosition })
			end,
		}, {
			Background = Roact.createElement("TextButton", {
				ZIndex = 1,
				Text = "",
				BorderSizePixel = 0,
				BackgroundColor3 = p.Theme.Overlay.Color,
				BackgroundTransparency = transparency,
				AutoButtonColor = false,
				Selectable = false,

				Position = UDim2.fromOffset(-position.X, -position.Y),
				Size = UDim2.fromOffset(self.props.screenSize.X, self.props.screenSize.Y),

				[Roact.Event.Activated] = function()
					if not self.wasDismissed then
						self.wasDismissed = true
						self.motor:setGoal(
							self.motorType(self.motorOptions.close.targetValue, self.motorOptions.close.springParams)
						)
					end
				end,
			}),

			PositionFrame = Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.new(
					udim.Scale,
					udim.Offset,
					self.props.openPositionY.Scale,
					self.props.openPositionY.Offset
				),
				ZIndex = 2,
			}, {
				BaseMenu = Roact.createElement(BaseMenu, {
					buttonProps = self.props.buttonProps,
					setFirstItemRef = self.props.setFirstItemRef,
					setFrameRef = self.props.setFrameRef,

					width = width,
					position = self.positionPercentBinding:map(function(value): UDim2
						local xScale = 0.5
						if flag or self.props.anchorPointOverride then
							if self.props.horizontalAlignment == Enum.HorizontalAlignment.Left then
								xScale = 0
							elseif self.props.horizontalAlignment == Enum.HorizontalAlignment.Right then
								xScale = 1
							end
						end

						if self.props.menuDirection == MenuDirection.Down then
							return UDim2.fromScale(xScale, value - 1)
						end
						return UDim2.fromScale(xScale, 1 - value)
					end),

					anchorPoint = anchorPointOverride,
					topElementRounded = self.props.topElementRounded,
					bottomElementRounded = self.props.bottomElementRounded,
					isElementBackgroundVisible = self.props.isElementBackgroundVisible,
					isElementDividerVisible = self.props.isElementDividerVisible,
					elementHeight = self.props.elementHeight,
					borderCornerRadius = self.props.borderCornerRadius,
					background = self.props.background,
					enableTokenOverride = self.props.enableTokenOverride,
					renderHeader = self.props.renderHeader,
					headerHeight = self.props.headerHeight,
					showDropShadow = self.props.showDropShadow,
					isRoactGamepadEnabled = self.props.isRoactGamepadEnabled,
				}),
			}),
		})
	end)
end

function ContextualMenu:didMount()
	if self.props.open then
		self.wasDismissed = false
		self.motor:setGoal(self.motorType(self.motorOptions.open.targetValue, self.motorOptions.open.springParams))
	end
end

function ContextualMenu:didUpdate(p, _)
	if self.props.open ~= p.open then
		if self.props.open then
			self.wasDismissed = false
			self.motor:setGoal(self.motorType(self.motorOptions.open.targetValue, self.motorOptions.open.springParams))
		else
			self.motor:setGoal(
				self.motorType(self.motorOptions.close.targetValue, self.motorOptions.close.springParams)
			)
		end
	end
end

function ContextualMenu:willUnmount()
	self.motor:destroy()
end

return ContextualMenu