local function createImmediateSignal()
	local dict = {}
	local threads = {}

	local Event = {}

	function Event.Connect(_, callback)
		local functions = {}
		function functions.Disconnect()
			dict[functions] = nil
		end
		dict[functions] = callback
		return functions
	end

	function Event.Wait()
		table.insert(threads, coroutine.running())
		return coroutine.yield()
	end

	local immediateSignal = { Event = Event }

	function immediateSignal:Fire(...)
		for _, callback in table.clone(dict) do
			task.spawn(callback, ...)
		end
		local previousThreads = threads
		threads = {}
		for _, callback in previousThreads do
			task.spawn(callback, ...)
		end
	end

	return immediateSignal
end

return createImmediateSignal