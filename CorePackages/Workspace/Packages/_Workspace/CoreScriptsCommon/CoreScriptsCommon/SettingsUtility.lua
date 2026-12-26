local function CreateSignal()
	local signal = {}

	local bindableEvent = Instance.new("BindableEvent")

	local args
	local last

	function signal:fire(...)
		args = { ... }
		last = select("#", ...)
		bindableEvent:Fire()
	end

	function signal:connect(callback)
		if not callback then
			error("connect(nil)", 2)
		end
		return bindableEvent.Event:Connect(function()
			callback(unpack(args, 1, last))
		end)
	end

	return signal
end

return { CreateSignal = CreateSignal }