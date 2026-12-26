local parent = script.Parent.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Error = LuauPolyfill.Error

local AbortSignal = {}
AbortSignal.__index = AbortSignal

function AbortSignal.new()
	local self = {}
	setmetatable(self, AbortSignal)

	self.aborted = false
	self.reason = Error.new("Undefined Error")

	self._signal = Instance.new("BindableEvent")

	return self
end

function AbortSignal.abort(reason)
	local abortSignal = AbortSignal.new()
	abortSignal.reason = reason or Error.new("Signal Aborted")
	return abortSignal
end

function AbortSignal.timeout(x: number)
	local abortSignal = AbortSignal.new()
	abortSignal.reason = Error.new("TimeoutError")
	task.delay(x / 1000, function()
		abortSignal:fire()
	end)
	return abortSignal
end

function AbortSignal:throwIfAborted()
	if self.aborted then
		error(self.reason)
	end
end

function AbortSignal:connect(onEvent)
	return self._signal.Event:Connect(onEvent)
end

function AbortSignal:fire()
	self.aborted = true
	self._signal:Fire()
end

return { AbortSignal = AbortSignal }