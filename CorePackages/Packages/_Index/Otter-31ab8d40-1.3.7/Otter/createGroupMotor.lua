-- 7 of 8 functions are the same as in Otter 1.3.7 (Roblox/otter, MIT) and take their names from there; others: the main chunk

local Package = script.Parent.Parent

local Object = require(Package.Collections).Object
local Signal = require(Package.Signal)
local createSignal = Signal.createSignal

local AnimationStepSignal = require(script.Parent.AnimationStepSignal)

local types = require(script.Parent.types)

local GroupMotor = {}
GroupMotor.__index = GroupMotor

local function createGroupMotor(initialValues)
	local states = {}

	for key, value in pairs(initialValues) do
		states[key] = {
			value = value,
			complete = true,
		}
	end

	local onComplete, fireOnComplete = createSignal()
	local onStep, fireOnStep = createSignal()

	local self = {
		__goals = {},
		__states = states,
		__allComplete = true,
		__onComplete = onComplete,
		__fireOnComplete = fireOnComplete,
		__onStep = onStep,
		__fireOnStep = fireOnStep,
		__running = false,
	}

	setmetatable(self, GroupMotor)

	return self
end

function GroupMotor:start(hasStartingValue: boolean)
	if self.__running then
		return
	end

	self.__connection = AnimationStepSignal:Connect(function(dt)
		self:step(dt)
	end)

	self.__running = true

	if hasStartingValue then
		self:step(0)
	end
end

function GroupMotor:stop()
	if self.__connection ~= nil then
		self.__connection:Disconnect()
		self.__running = false
	end
end

function GroupMotor:step(dt: number)
	if self.__allComplete then
		return
	end

	local allComplete = true
	local values = {}

	for key, state in pairs(self.__states) do
		if not state.complete then
			local goal = self.__goals[key]

			if goal ~= nil then
				local maybeNewState = goal.step(state, dt)

				if maybeNewState ~= nil then
					state = maybeNewState
					self.__states[key] = maybeNewState
				end
			else
				state.complete = true
			end

			if not state.complete then
				allComplete = false
			end
		end

		values[key] = state.value
	end

	local wasAllComplete = self.__allComplete
	self.__allComplete = allComplete

	self.__fireOnStep(values)

	if self.__allComplete and not wasAllComplete and self.__running then
		self:stop()
		self.__fireOnComplete(values)
	end
end

function GroupMotor:setGoal(goals)
	self.__goals = Object.assign({}, self.__goals, goals)

	local hasStartingValue = false
	local values = {}
	for key, goal in pairs(goals) do
		local state = self.__states[key]
		if goal.startingValue then
			hasStartingValue = true
			state.value = goal.startingValue
			if state.initialValue then
				state.initialValue = goal.startingValue
			end
		end
		values[key] = state.value

		if state == nil then
			error(("Cannot set goal for the value %s because it doesn't exist"):format(tostring(key)), 2)
		end

		state.complete = false
	end

	self.__allComplete = false
	self:start(hasStartingValue)
end

function GroupMotor:onStep(callback)
	local subscription = self.__onStep:subscribe(callback)

	return function()
		subscription:unsubscribe()
	end
end

function GroupMotor:onComplete(callback)
	local subscription = self.__onComplete:subscribe(callback)

	return function()
		subscription:unsubscribe()
	end
end

function GroupMotor:destroy()
	self:stop()
end

return createGroupMotor