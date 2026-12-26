local ChatUtil = {}

function ChatUtil.Signal()
	local functions = {}

	local bindableEvent = Instance.new("BindableEvent")

	local args
	local last

	function functions:fire(...)
		args = { ... }
		last = select("#", ...)
		bindableEvent:Fire()
	end

	function functions:connect(callback)
		if not callback then error("connect(nil)", 2) end
		return bindableEvent.Event:connect(function()
			callback(unpack(args, 1, last))
		end)
	end

	function functions:wait()
		bindableEvent.Event:wait()
		assert(args, "Missing arg data, likely due to :TweenSize/Position corrupting threadrefs.")
		return unpack(args, 1, last)
	end

	return functions
end

return ChatUtil