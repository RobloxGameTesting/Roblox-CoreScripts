local RunService = game:GetService("RunService")

local parent = script.Parent.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local core = parent3.Core

local Roact = require(parent4.Roact)
local t = require(parent4.t)
local Otter = require(parent4.Otter)
local ImageSetComponent = require(core.ImageSet.ImageSetComponent)
local Button = ImageSetComponent.Button
local withStyle = require(core.Style.withStyle)
local NavigationDirection = require(script.Parent.NavigationDirection)

local options = {
	dampingRatio = 1,
	frequency = 3.5,
}

local ArrowNav = Roact.PureComponent:extend("ArrowNav")

ArrowNav.validateProps = t.intersection(
	t.strictInterface({
		AnchorPoint = t.optional(t.Vector2),
		Position = t.optional(t.UDim2),
		Image = t.table,
		Visible = t.optional(t.union(t.boolean, t.table)),
		navDirection = t.optional(t.userdata),
		onPressHoldInputBegan = t.optional(t.callback),
		onPressHoldInputEnded = t.optional(t.callback),

		defaultUseProps = t.optional(t.strictInterface({
			scrollingFrameRef = t.table,

			buttonRefs = t.optional(t.table),
			buttonWidth = t.optional(t.number),
			numButtons = t.optional(t.number),
			padOutsideEdges = t.optional(t.boolean),
			buttonPadding = t.number,
			updateCanvasPosition = t.callback,
		})),
	}),
	function(p)
		if p.defaultUseProps then
			if p.defaultUseProps.buttonRefs ~= nil then
				if p.defaultUseProps.buttonWidth ~= nil then
					return false, "Cannot set both buttonWidth and buttonRefs"
				end
				if p.defaultUseProps.numButtons ~= nil then
					return false, "Cannot set both numButtons and buttonRefs"
				end
			end
			if p.defaultUseProps.buttonWidth ~= nil and p.defaultUseProps.numButtons == nil then
				return false, "If setting buttonWidth must also set numButtons"
			end
			if p.defaultUseProps.buttonWidth == nil and p.defaultUseProps.numButtons ~= nil then
				return false, "If setting numButtons must also set buttonWidth"
			end

			if
				p.defaultUseProps.buttonRefs == nil
				and p.defaultUseProps.buttonWidth == nil
				and p.defaultUseProps.numButtons == nil
			then
				return false, "Must set either buttonRefs or (buttonWidth and numButtons)"
			end
		end
		return true
	end
)

ArrowNav.defaultProps = {
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.new(0, 0, 0, 0),
	Visible = true,
}

function ArrowNav:init()
	self.holdConn = nil
	self.timeOfInputBegan = 0

	function self.handleInputBegan(_, navDirection)
		local propsNavDirection = self.props.navDirection
		if self.props.onPressHoldInputBegan then
			self.props.onPressHoldInputBegan(navDirection, propsNavDirection)
		else
			self:onPressHoldInputBegan(navDirection, propsNavDirection)
		end
	end

	function self.handleInputEnded(_, navDirection)
		local propsNavDirection = self.props.navDirection
		if self.props.onPressHoldInputEnded then
			self.props.onPressHoldInputEnded(navDirection, propsNavDirection)
		else
			self:onPressHoldInputEnded(navDirection, propsNavDirection)
		end
	end
end

function ArrowNav:getGoal(navDirection)
	return Otter.spring(self:getScrollToLocation(navDirection), options)
end

function ArrowNav:didMount()
	self:setMotor(0)
end

function ArrowNav:setMotor(motor: number)
	self.motor = Otter.createSingleMotor(motor)
	self.motor:onStep(function(x)
		self.props.defaultUseProps.updateCanvasPosition(Vector2.new(x, 0))
	end)
	self.motor:onComplete(function(x)
		self.props.defaultUseProps.updateCanvasPosition(Vector2.new(x, 0))
	end)
end

function ArrowNav:render()
	return withStyle(function(p)
		local theme = p.Theme
		return Roact.createElement(Button, {
			AnchorPoint = self.props.AnchorPoint,
			Position = self.props.Position,
			Image = self.props.Image,
			Visible = self.props.Visible,
			BackgroundTransparency = 1,
			ImageColor3 = theme.IconEmphasis.Color,
			Size = UDim2.fromOffset(36, 36),
			[Roact.Event.InputBegan] = self.handleInputBegan,
			[Roact.Event.InputEnded] = self.handleInputEnded,
		})
	end)
end

function ArrowNav:willUnmount()
	self:disconnectHoldConn()
	if self.motor then
		self.motor:destroy()
		self.motor = nil
	end
end

function ArrowNav:getNewCanvasPosition(x: number)
	local current = self.props.defaultUseProps.scrollingFrameRef.current
	return current.CanvasPosition + Vector2.new(x, 0)
end

function ArrowNav:disconnectHoldConn()
	if self.holdConn == nil then
		return
	end
	self.holdConn:Disconnect()
	self.holdConn = nil
end

function ArrowNav:onPressHoldInputBegan(navDirection, navDirection2)
	if navDirection.UserInputState ~= Enum.UserInputState.Begin then
		return
	end
	self.timeOfInputBegan = tick()
	self:disconnectHoldConn()
	self.holdConn = RunService.RenderStepped:connect(function(dt)
		local elapsed = tick() - self.timeOfInputBegan
		local isLeft = NavigationDirection.IsLeft
		local sign = if navDirection2 == isLeft then -1 else 1
		local newCanvasPosition = self:getNewCanvasPosition(sign * 500 * dt * elapsed ^ 2)
		self.props.defaultUseProps.updateCanvasPosition(newCanvasPosition)
	end)
end

function ArrowNav:onPressHoldInputEnded(navDirection, navDirection2)
	if navDirection.UserInputState ~= Enum.UserInputState.End then
		return
	end
	local current = self.props.defaultUseProps.scrollingFrameRef.current
	if tick() - self.timeOfInputBegan <= 0.5 then
		if self.motor then
			self.motor:destroy()
		end
		self:setMotor(current.CanvasPosition.X)
		self.motor:setGoal(self:getGoal(navDirection2))
	else
		self.motor:setGoal(Otter.instant(current.CanvasPosition.X))
	end
	self:disconnectHoldConn()
end

function ArrowNav:getScrollToLocation(p)
	local buttonSizes = self:getButtonSizes()

	if p == NavigationDirection.IsLeft then
		return self:getScrollToLeftLocation(buttonSizes)
	end
	return self:getScrollToRightLocation(buttonSizes)
end

function ArrowNav:getButtonSizes()
	local buttonRefs = self.props.defaultUseProps.buttonRefs
	local buttonWidth = self.props.defaultUseProps.buttonWidth
	local numButtons = self.props.defaultUseProps.numButtons

	if buttonWidth and numButtons then
		return table.create(numButtons, buttonWidth)
	end

	local result = {}
	for _, buttonRef in ipairs(buttonRefs) do
		local x = buttonRef.current and buttonRef.current.AbsoluteSize.X or 0
		table.insert(result, x)
	end
	return result
end

function ArrowNav:getScrollToLeftLocation(buttonSizes)
	local current = self.props.defaultUseProps.scrollingFrameRef.current
	local buttonPadding = self.props.defaultUseProps.buttonPadding

	local x = current.CanvasPosition.X - current.AbsoluteSize.X * 0.4

	local scrollToLeftLocation = 0
	for _, buttonSize in ipairs(buttonSizes) do
		if x <= scrollToLeftLocation + buttonSize + buttonPadding then
			break
		end
		scrollToLeftLocation += buttonSize + buttonPadding
	end

	return scrollToLeftLocation
end

function ArrowNav:getScrollToRightLocation(buttonSizes)
	local current = self.props.defaultUseProps.scrollingFrameRef.current
	local buttonPadding = self.props.defaultUseProps.buttonPadding
	local padOutsideEdges = self.props.defaultUseProps.padOutsideEdges

	local x = current.CanvasPosition.X + current.AbsoluteSize.X * 0.4

	local scrollToRightLocation = -current.AbsoluteSize.X
	if padOutsideEdges then
		scrollToRightLocation += buttonPadding
	end
	for _, buttonSize in ipairs(buttonSizes) do
		if scrollToRightLocation > x then
			break
		end
		scrollToRightLocation += buttonSize + buttonPadding
	end

	return scrollToRightLocation
end

return ArrowNav