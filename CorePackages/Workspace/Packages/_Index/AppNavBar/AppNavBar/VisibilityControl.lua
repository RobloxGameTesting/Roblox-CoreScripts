local UserInputService = game:GetService("UserInputService")

local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Otter = require(parent2.Otter)
local SharedFlags = require(parent2.SharedFlags)

local defineFastFlag = game:DefineFastFlag("AppIaScrollAwayIgnoreHorizontal", false)
local defineFastInt = game:DefineFastInt("AppIaScrollAwayThreshold", 10)
local FFlagAppIaScrollAwayPinHeader = SharedFlags.FFlagAppIaScrollAwayPinHeader
local FFlagAppIaScopedScrollAway = SharedFlags.FFlagAppIaScopedScrollAway
local FFlagEnableScrollAwayContentScrollableFix = SharedFlags.FFlagEnableScrollAwayContentScrollableFix
local FFlagPauseScrollAwayForNotificationsDropdown = SharedFlags.FFlagPauseScrollAwayForNotificationsDropdown

local options = {
	dampingRatio = 1,
	frequency = 3,
	restingVelocityLimit = 0.1,
	restingPositionLimit = 0.1,
}

local class = {
	binding = nil,
	motor = nil,
}
class.__index = class

function class.create(p: number)
	local binding, v = React.createBinding(p)
	local singleMotor = Otter.createSingleMotor(p)
	singleMotor:onStep(v)

	local self = {
		binding = binding,
		motor = singleMotor,
	}
	setmetatable(self, class)

	return self
end

function class:destroy()
	self.motor:destroy()
end

function class:getBinding()
	return self.binding
end

function class:show()
	self.motor:setGoal(Otter.spring(1, options))
end

function class:hide()
	self.motor:setGoal(Otter.spring(0, options))
end

function class:update(p: number)
	local value = self.binding:getValue() + p
	local clamped = math.clamp(value, 0, 1)
	self.motor:setGoal(Otter.instant(clamped))
end

function class:finishUp()
	if self.binding:getValue() < 0.5 then
		self:hide()
	else
		self:show()
	end
end

local class2 = {
	enabled = false,
	header = nil,
	footer = nil,
	footerVisible = false,

	headerScrollAwayDisabled = if FFlagAppIaScrollAwayPinHeader then false else nil,

	globalTouchDisabled = if FFlagAppIaScopedScrollAway then false else nil,
	connections = nil,
	touching = false,
	moving = false,
	touchPositionX = 0,
	touchPositionY = 0,
	horizontalLocked = false,
	scrollDistance = 50,
	contentScrollable = true,
	pauseCount = 0,
}

class2.__index = class2

local instance

function class2:onTouchMoved(p: number)
	if FFlagPauseScrollAwayForNotificationsDropdown and self.pauseCount > 0 then
		return
	end
	if FFlagEnableScrollAwayContentScrollableFix and not self.contentScrollable then
		return
	end
	local ratio = p / self.scrollDistance

	if self.footerVisible then
		self.footer:update(ratio)
	end

	if FFlagAppIaScrollAwayPinHeader then
		if not self.headerScrollAwayDisabled then
			self.header:update(ratio)
		end
	else
		self.header:update(ratio)
	end
end

function class2:onTouchEnded()
	if FFlagPauseScrollAwayForNotificationsDropdown and self.pauseCount > 0 then
		return
	end

	if self.footerVisible then
		self.footer:finishUp()
	end

	if FFlagAppIaScrollAwayPinHeader then
		if not self.headerScrollAwayDisabled then
			self.header:finishUp()
		end
	else
		self.header:finishUp()
	end
end

function class2:connectTouch()
	if self.connections ~= nil then
		return
	end
	self.connections = {}
	self.connections.started = UserInputService.TouchStarted:Connect(function(p)
		self.touching = true
		if defineFastFlag then
			self.moving = false
			self.horizontalLocked = false
			self.touchPositionX = p.Position.X
		end
		self.touchPositionY = p.Position.Y
	end)
	self.connections.moved = UserInputService.TouchMoved:Connect(function(input)
		if not self.touching then
			return
		end
		if defineFastFlag and self.horizontalLocked then
			return
		end
		local y = input.Position.Y
		if not self.moving then
			if defineFastFlag then
				local x = input.Position.X
				local difference = math.abs(x - self.touchPositionX)
				local difference2 = math.abs(y - self.touchPositionY)

				if difference > defineFastInt and difference > difference2 then
					self.horizontalLocked = true
					return
				end
				if difference2 > defineFastInt then
					self.moving = true
					self.touchPositionY = y
				end
			elseif math.abs(y - self.touchPositionY) > defineFastInt then
				self.moving = true
				self.touchPositionY = y
			end

			return
		end
		local difference = y - self.touchPositionY
		self.touchPositionY = y
		self:onTouchMoved(difference)
	end)
	self.connections.ended = UserInputService.TouchEnded:Connect(function(_)
		if not self.touching then
			return
		end
		self.touching = false
		self.moving = false
		if defineFastFlag then
			self.horizontalLocked = false
		end
		self:onTouchEnded()
	end)
end

function class2:disconnectTouch()
	if self.connections == nil then
		return
	end
	for _, connection in pairs(self.connections) do
		connection:Disconnect()
	end
	self.connections = nil
end

function class2:isEnabled()
	return self.enabled
end

function class2:setEnabled(enabled: boolean)
	if self.enabled == enabled then
		return
	end
	self.enabled = enabled
	if enabled then
		if FFlagAppIaScopedScrollAway then
			if not self.globalTouchDisabled then
				self:connectTouch()
			end
		else
			self:connectTouch()
		end
	else
		self:disconnectTouch()
		if FFlagEnableScrollAwayContentScrollableFix then
			self.contentScrollable = true
		end
	end
end

function class2:setGlobalTouchEnabled(globalTouchEnabled: boolean)
	self.globalTouchDisabled = not globalTouchEnabled
	if globalTouchEnabled then
		if self.enabled then
			self:connectTouch()
		end
	else
		self:disconnectTouch()
	end
end

function class2:setContentScrollable(contentScrollable: boolean)
	if self.contentScrollable == contentScrollable then
		return
	end
	if not contentScrollable then
		self:show()
	end
	self.contentScrollable = contentScrollable
end

function class2:setFooterVisible(footerVisible: boolean)
	if self.footerVisible == footerVisible then
		return
	end
	self.footerVisible = footerVisible
	if footerVisible then
		self.footer:show()
	else
		self.footer:hide()
	end
end

function class2:getHeaderBinding()
	return self.header:getBinding()
end

function class2:getFooterBinding()
	return self.footer:getBinding()
end

function class2:setHeaderScrollAwayDisabled(headerScrollAwayDisabled: boolean)
	if not FFlagAppIaScrollAwayPinHeader then
		return
	end
	self.headerScrollAwayDisabled = headerScrollAwayDisabled
	if headerScrollAwayDisabled then
		self.header:show()
	end
end

function class2:show()
	if FFlagEnableScrollAwayContentScrollableFix then
		self.contentScrollable = true
	end
	self.header:show()
	if self.footerVisible then
		self.footer:show()
	end
end

function class2:hide()
	if FFlagAppIaScrollAwayPinHeader then
		if not self.headerScrollAwayDisabled then
			self.header:hide()
		end
	else
		self.header:hide()
	end
	if self.footerVisible then
		self.footer:hide()
	end
end

function class2:pause()
	self.pauseCount += 1
	if self.pauseCount == 1 then
		self.header:show()
		if self.footerVisible then
			self.footer:show()
		end
	end
	local done = false
	return function()
		if done then
			return
		end
		done = true
		self.pauseCount -= 1
	end
end

function class2.getInstance()
	if not instance then
		instance = {}
		setmetatable(instance, class2)
		instance:initialize()
	end
	return instance
end

function class2:initialize()
	self.header = class.create(1)

	self.footer = class.create(0)
end

function class2:destroy()
	self.header:destroy()
	self.footer:destroy()
	self:disconnectTouch()
	instance = nil
end

function class2:setScrollDistance(scrollDistance: number)
	if scrollDistance == 0 then
		return
	end
	self.scrollDistance = scrollDistance
end

local VisibilityControl = {}

function VisibilityControl.isEnabled()
	return class2.getInstance():isEnabled()
end
function VisibilityControl.setEnabled(enabled: boolean)
	class2.getInstance():setEnabled(enabled)
end
function VisibilityControl.getHeaderBinding()
	return class2.getInstance():getHeaderBinding()
end
function VisibilityControl.getFooterBinding()
	return class2.getInstance():getFooterBinding()
end
function VisibilityControl.setFooterVisible(footerVisible: boolean)
	class2.getInstance():setFooterVisible(footerVisible)
end
if FFlagAppIaScrollAwayPinHeader then
	VisibilityControl.setHeaderScrollAwayDisabled = function(headerScrollAwayDisabled: boolean)
		class2.getInstance():setHeaderScrollAwayDisabled(headerScrollAwayDisabled)
	end
else
	VisibilityControl.setHeaderScrollAwayDisabled = nil
end

function VisibilityControl.show()
	class2.getInstance():show()
end
function VisibilityControl.hide()
	class2.getInstance():hide()
end
function VisibilityControl.destroy()
	class2.getInstance():destroy()
end
function VisibilityControl.setScrollDistance(scrollDistance: number)
	class2.getInstance():setScrollDistance(scrollDistance)
end
if FFlagAppIaScopedScrollAway then
	VisibilityControl.setGlobalTouchEnabled = function(globalTouchEnabled: boolean)
		class2.getInstance():setGlobalTouchEnabled(globalTouchEnabled)
	end
else
	VisibilityControl.setGlobalTouchEnabled = nil
end

if FFlagAppIaScopedScrollAway then
	VisibilityControl.onTouchMoved = function(p: number)
		local instance = class2.getInstance()
		if instance.enabled then
			instance:onTouchMoved(p)
		end
	end
else
	VisibilityControl.onTouchMoved = nil
end

if FFlagAppIaScopedScrollAway then
	VisibilityControl.onTouchEnded = function()
		local instance = class2.getInstance()
		if instance.enabled then
			instance:onTouchEnded()
		end
	end
else
	VisibilityControl.onTouchEnded = nil
end

function VisibilityControl.setContentScrollable(contentScrollable: boolean)
	class2.getInstance():setContentScrollable(contentScrollable)
end
function VisibilityControl.pause()
	return class2.getInstance():pause()
end

return VisibilityControl