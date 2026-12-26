return function(object, value, url)
	assert(type(value) == "number", "Expected beatInterval to be a number")

	local text = string.format("%s%d", "heartbeat", value)

	object:setRBXEventStream(text, "pageHeartbeat", { url = url })
end