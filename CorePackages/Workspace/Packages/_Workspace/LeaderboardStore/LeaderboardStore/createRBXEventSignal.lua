local parent = script.Parent
local parent2 = parent.Parent
local Signals = require(parent2.Signals)

local function defaultFilter(...)
	return select(1, ...)
end

local function createRBXEventSignal(object, p, callback)
	local signal, fn = Signals.createSignal(p)

	local fn2 = if callback ~= nil then callback else defaultFilter

	local connection = object:Connect(function(...)
		fn(fn2(...))
	end)

	return signal, connection
end

return createRBXEventSignal