local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local Immutable = require(MomentsCommon.Utils.Immutable)

local Signal = {}

Signal.__index = Signal

function Signal.new()
	local self = { _listeners = {} }

	setmetatable(self, Signal)

	return self
end

function Signal:connect(callback)
	local state = {
		callback = callback,
		isConnected = true,
	}
	self._listeners = Immutable.Append(self._listeners, state)

	local function disconnect()
		state.isConnected = false
		self._listeners = Immutable.RemoveValueFromList(self._listeners, state)
	end

	return { disconnect = disconnect }
end

function Signal:fire(...)
	for _, listener in ipairs(self._listeners) do
		if listener.isConnected then
			listener.callback(...)
		end
	end
end

return Signal