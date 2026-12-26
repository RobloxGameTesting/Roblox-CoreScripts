-- 6 of 7 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local React = require(parent4.React)
local invariant = require(parent3.utils.invariant)

local StackViewCard = React.Component:extend("StackViewCard")

function StackViewCard:init()
	local currentNavIndex = self.props.navigation.state.index

	self._isMounted = false
	self._positionLastValue = currentNavIndex

	self._ref = React.createRef()
end

function StackViewCard:render()
	local forceHidden = self.props.forceHidden
	local cardColor3 = self.props.cardColor3
	local initialPosition = self.props.initialPosition
	local renderScene = self.props.renderScene
	local scene = self.props.scene

	invariant(type(renderScene) == "function", "renderScene must be a function")

	return React.createElement("Frame", {
		Position = initialPosition,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = cardColor3,
		BackgroundTransparency = if cardColor3 == nil then 1 else nil,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		Visible = not forceHidden,
		ref = self._ref,
	}, { Content = renderScene(scene) })
end

function StackViewCard:didMount()
	self._isMounted = true

	local position = self.props.position
	self._positionDisconnector = position:onStep(function(...)
		self:_onPositionStep(...)
	end)
end

function StackViewCard:willUnmount()
	self._isMounted = false

	if self._positionDisconnector then
		self._positionDisconnector()
		self._positionDisconnector = nil
	end
end

function StackViewCard:didUpdate(oldProps)
	local position = self.props.position
	local positionStep = self.props.positionStep

	if position ~= oldProps.position then
		self._positionDisconnector()
		self._positionDisconnector = position:onStep(function(...)
			self:_onPositionStep(...)
		end)
	end

	if positionStep ~= oldProps.positionStep then
		self:_onPositionStep(self._positionLastValue)
	end
end

function StackViewCard:_onPositionStep(value)
	if not self._isMounted then
		return
	end

	local positionStep = self.props.positionStep

	if positionStep then
		positionStep(self._ref, value)
	end

	self._positionLastValue = value
end

return StackViewCard