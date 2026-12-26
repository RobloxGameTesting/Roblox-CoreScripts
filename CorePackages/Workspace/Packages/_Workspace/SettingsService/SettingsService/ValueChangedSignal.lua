local parent = script.Parent
local parent2 = parent.Parent

local AppCommonLib = require(parent2.AppCommonLib)
local Signal = AppCommonLib.Signal
local Types = require(parent.Types)

local ValueChangedSignal = {}
ValueChangedSignal.__index = ValueChangedSignal

function ValueChangedSignal.new(value)
	local self = {}
	self._value = value
	self._changeSignal = Signal.new()
	return setmetatable(self, ValueChangedSignal)
end

function ValueChangedSignal:get()
	return self._value
end

function ValueChangedSignal:set(value)
	if self._value ~= value then
		self._value = value
		self._changeSignal:fire(value)
	end
end

function ValueChangedSignal:signal()
	return self._changeSignal
end

function ValueChangedSignal:connect(onChange, callback)
	local connection = self._changeSignal:connect(onChange)
	if callback == true then
		onChange(self._value)
	end
	return connection
end

return ValueChangedSignal