local parent = script.Parent
local parent2 = parent.Parent

local AppCommonLib = require(parent2.AppCommonLib)
local Signal = AppCommonLib.Signal

local ObservableValue = {}
ObservableValue.__index = ObservableValue

local function defaultCompareFn(a, b): boolean
	return a == b
end

function ObservableValue.new(value, isEqual)
	local self = {}

	self._isEqual = isEqual or defaultCompareFn
	self._value = value
	self._changeSignal = Signal.new()
	return setmetatable(self, ObservableValue)
end

function ObservableValue:get()
	return self._value
end

function ObservableValue:set(value)
	if not self._isEqual(self._value, value) then
		self._value = value
		self._changeSignal:fire(value)
	end
end

function ObservableValue:connect(onChange, callback)
	local connection = self._changeSignal:connect(onChange)
	if callback == true then
		onChange(self._value)
	end
	return connection
end

function ObservableValue:__tostring(): string
	return "ObservableValue(" .. tostring(self._value) .. ")"
end

return ObservableValue