local function waitForFirst(...)
	local bindableEvent = Instance.new("BindableEvent")
	local args = { ... }

	local function fire(...)
		for i = 1, #args do
			args[i]:Disconnect()
		end

		return bindableEvent:Fire(...)
	end

	for i = 1, #args do
		args[i] = args[i]:Connect(fire)
	end

	return bindableEvent.Event:Wait()
end

return waitForFirst