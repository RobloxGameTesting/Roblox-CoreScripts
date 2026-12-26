local VrSpatialUi = script:FindFirstAncestor("VrSpatialUi")
local parent = VrSpatialUi.Parent
local Otter = require(parent.Otter)
local Observable = require(parent.Observable)

local function pendingHideAnimation() end

local config = {
	Default = {
		dampingRatio = 1,
		frequency = 4.5,
	},
	Slower = {
		dampingRatio = 1,
		frequency = 0.66,
	},
}
local PanelManagedAnimatable = {}

PanelManagedAnimatable.__index = PanelManagedAnimatable

function PanelManagedAnimatable:checkIfAnimateNeeded(currentGoal: number): boolean
	return currentGoal ~= self._currentGoal
end

function PanelManagedAnimatable:hideAndBlockAnimationUntilLookBackAgain()
	self._ignoreAnimateShow = true
	self:animateHideIfNeeded(true)
end

function PanelManagedAnimatable:animateHideIfNeeded(flag: boolean)
	if not flag then
		self._ignoreAnimateShow = false
	end
	if
		not self:checkIfAnimateNeeded(1)
		or self._pendingHideAnimation and self._pendingHideAnimation ~= pendingHideAnimation
	then
		return
	end
	self._currentGoal = 1
	self:animateToGoal(self._currentGoal, config.Slower)
end

function PanelManagedAnimatable:animateShowIfNeeded()
	if not self:checkIfAnimateNeeded(0) or self._ignoreAnimateShow then
		return
	end
	self:cancelPendingTaskIfNeeded()
	self._currentGoal = 0
	self:animateToGoal(self._currentGoal, config.Default)

	local _pendingHideAnimation
	function self._pendingHideAnimation()
		if self._pendingHideAnimation == _pendingHideAnimation then
			self._pendingHideAnimation = pendingHideAnimation
			self:animateToGoal(1, config.Slower)
		end
	end
	_pendingHideAnimation = self._pendingHideAnimation
	task.delay(3, self._pendingHideAnimation)
end

function PanelManagedAnimatable:animateToGoal(p, p2)
	self._fadeTransparencyMotor:stop()
	self._fadeTransparencyMotor:setGoal(Otter.spring(p, p2))
end

function PanelManagedAnimatable:isTargetVisible(): boolean
	return self._targetInstance.GroupTransparency == 0
end

function PanelManagedAnimatable:reset()
	self._fadeTransparencyMotor:stop()
	self:cancelPendingTaskIfNeeded()
	self._ignoreAnimateShow = false
	self._currentGoal = -1
	self._targetInstance.GroupTransparency = 0
	self._visibilityObservable:set(true)
end

function PanelManagedAnimatable:cancelPendingTaskIfNeeded()
	self._pendingHideAnimation = pendingHideAnimation
end

function PanelManagedAnimatable.create(instance, visibilityObservable, flag: boolean?)
	local targetInstance
	for _, descendant in ipairs(instance:GetDescendants()) do
		if descendant.Name == "AnimatablePanelManagedContent" then
			targetInstance = descendant
			break
		end
	end
	if targetInstance == nil then
		return nil
	end
	if flag then
		targetInstance.GroupTransparency = 1
	end
	visibilityObservable:set(targetInstance.GroupTransparency == 0)
	local singleMotor = Otter.createSingleMotor(if flag then 1 else 0)
	singleMotor:onStep(function(groupTransparency)
		targetInstance.GroupTransparency = groupTransparency
		visibilityObservable:set(targetInstance.GroupTransparency == 0)
	end)

	local self = {
		_targetInstance = targetInstance,
		_fadeTransparencyMotor = singleMotor,
		_currentGoal = -1,
		_pendingHideAnimation = pendingHideAnimation,
		_ignoreAnimateShow = false,
		_visibilityObservable = visibilityObservable,
	}
	setmetatable(self, PanelManagedAnimatable)
	return self
end

return PanelManagedAnimatable