-- 7 of 8 functions are the same as in Otter 1.3.7 (Roblox/otter, MIT) and take their names from there; others: the main chunk

local parent = script.Parent.Parent

local Signal = require(parent.Signal)
local createSignal = Signal.createSignal

local AnimationStepSignal = require(script.Parent.AnimationStepSignal)

local types = require(script.Parent.types)

local SingleMotor = {}
SingleMotor.__index = SingleMotor

local function createSingleMotor(initialValue)
	local onComplete, fireOnComplete = createSignal()
	local onStep, fireOnStep = createSignal()

	local self = {
		__goal = nil,
		__state = {
			value = initialValue,
			complete = true,
		},
		__onComplete = onComplete,
		__fireOnComplete = fireOnComplete,
		__onStep = onStep,
		__fireOnStep = fireOnStep,
		__running = false,
	}

	setmetatable(self, SingleMotor)

	return self
end

function SingleMotor:start()
	if self.__running then
		return
	end

	self.__connection = AnimationStepSignal:Connect(function(dt)
		self:step(dt)
	end)

	self.__running = true

	if self.__goal and self.__goal.startingValue then
		self.__state.value = self.__goal.startingValue
		if self.__state.initialValue then
			self.__state.initialValue = self.__goal.startingValue
		end
		self:step(0)
	end
end

function SingleMotor:stop()
	if self.__connection ~= nil then
		self.__connection:Disconnect()
	end

	self.__running = false
end

function SingleMotor:step(dt: number)
	if self.__state.complete then
		return
	end

	if self.__goal == nil then
		return
	end

	local newState = self.__goal.step(self.__state, dt)

	if newState ~= nil then
		self.__state = newState
	end

	self.__fireOnStep(self.__state.value)

	if self.__state.complete and self.__running then
		self:stop()
		self.__fireOnComplete(self.__state.value)
	end
end

function SingleMotor:setGoal(goal)
	self.__goal = goal
	self.__state.complete = false
	self:start()
end

function SingleMotor:onStep(callback)
	local subscription = self.__onStep:subscribe(callback)

	return function()
		subscription:unsubscribe()
	end
end

function SingleMotor:onComplete(callback)
	local subscription = self.__onComplete:subscribe(callback)

	return function()
		subscription:unsubscribe()
	end
end

function SingleMotor:destroy()
	self:stop()
end

return createSingleMotor