-- 2 of 2 functions are the same as in EventPropagation 2.2.0 (Roblox/focus-navigation, MIT) and take their names from there

local Event = {}
Event.__index = Event

function Event.new(targetInstance, currentInstance, eventName: string, phase: string, synthetic: boolean?, eventData)
	local self = {
		cancelled = false,
		phase = phase,
		currentInstance = currentInstance,
		targetInstance = targetInstance,
		eventName = eventName,
		synthetic = synthetic or false,
		eventData =
			if type(eventData) == "table" and not table.isfrozen(eventData) then table.freeze(eventData) else eventData,
	}

	setmetatable(self, Event)
	return self
end

function Event:cancel()
	self.cancelled = true
end

return Event