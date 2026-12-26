local NotificationsCommon = script:FindFirstAncestor("NotificationsCommon")
local Logger = require(NotificationsCommon.Logger)

local states = {}

local function logListenerError(message)
	Logger:error("DeeplinkTapListeners: a listener failed: {}", tostring(message))
end

local function connect(listener)
	local state = { listener = listener, connected = true }
	table.insert(states, state)
	return function()
		if not state.connected then
			return
		end
		state.connected = false
		local index = table.find(states, state)
		if index then
			table.remove(states, index)
		end
	end
end

local function notify(p)
	for _, v in table.clone(states) do
		if v.connected then
			xpcall(v.listener, logListenerError, p)
		end
	end
end

return {
	connect = connect,
	notify = notify,
}