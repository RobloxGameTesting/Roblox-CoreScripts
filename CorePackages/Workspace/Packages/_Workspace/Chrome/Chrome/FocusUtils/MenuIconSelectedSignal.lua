local parent = script.Parent.Parent
local parent2 = parent.Parent

local AppCommonLib = require(parent2.AppCommonLib)
local Signal = AppCommonLib.Signal

local class = {}
class.__index = class

function class.new()
	local self = {
		_value = false,
		_changeSignal = Signal.new(),
	}
	return setmetatable(self, class)
end

function class:get()
	return self._value
end

function class:set(value: boolean)
	if self._value ~= value then
		self._value = value
		self._changeSignal:fire(value)
	end
end

function class:connect(onChange, callback)
	local connection = self._changeSignal:connect(onChange)
	if callback == true then
		onChange(self._value)
	end
	return connection
end

return class.new()