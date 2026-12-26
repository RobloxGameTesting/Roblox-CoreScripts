-- 7 of 7 functions are the same as in Roact in ReactRoblox 17.3.14 (Roblox/roact, Apache-2.0) and take their names from there

local Packages = script.Parent.Parent.Parent.Parent

local console = require(Packages.Shared).console

local EventStatus = {
	Disabled = "Disabled",
	Suspended = "Suspended",
	Enabled = "Enabled",
}

local SingleEventManager = {}
SingleEventManager.__index = SingleEventManager

function SingleEventManager.new(instance)
	return setmetatable({
		_suspendedEventQueue = {},

		_connections = {},

		_listeners = {},
		_status = "Disabled",
		_isResuming = false,

		_instance = instance,
	}, SingleEventManager)
end

function SingleEventManager:connectEvent(key, listener)
	self:_connect(key, self._instance[key], listener)
end

function SingleEventManager:connectPropertyChange(key, listener)
	local success, event = pcall(self._instance.GetPropertyChangedSignal, self._instance, key)

	if not success then
		error(
			string.format(
				"Cannot get changed signal on property %q: %s",
				tostring(key),
				event
			),
			0
		)
	end

	self:_connect("Change." .. key, event, listener)
end

function SingleEventManager:_connect(eventKey, event, listener)
	if listener == nil then
		if self._connections[eventKey] ~= nil then
			self._connections[eventKey]:Disconnect()
			self._connections[eventKey] = nil
		end

		self._listeners[eventKey] = nil
	else
		if self._connections[eventKey] == nil then
			self._connections[eventKey] = event:Connect(function(...)
				if self._status == "Enabled" then
					self._listeners[eventKey](self._instance, ...)
				elseif self._status == "Suspended" then
					local argumentCount = select("#", ...)
					table.insert(self._suspendedEventQueue, { eventKey, argumentCount, ... })
				end
			end)
		end

		self._listeners[eventKey] = listener
	end
end

function SingleEventManager:suspend()
	self._status = "Suspended"
end

function SingleEventManager:resume()
	if self._isResuming then
		return
	end

	self._isResuming = true

	for _, eventInvocation in self._suspendedEventQueue do
		local listener = self._listeners[eventInvocation[1]]
		local argumentCount = eventInvocation[2]

		if listener == nil then
			continue
		end
		local listenerCo = coroutine.create(listener)
		local success, result = coroutine.resume(
			listenerCo,
			self._instance,
			unpack(eventInvocation, 3, 2 + argumentCount)
		)

		if not success then
			console.warn("%s", result)
		end
	end

	self._isResuming = false
	self._status = "Enabled"
	table.clear(self._suspendedEventQueue)
end

return SingleEventManager