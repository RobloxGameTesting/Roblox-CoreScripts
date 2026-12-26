local fireEventStream = require(script.Parent.Parent.FireEvent.fireEventStream)
local fireDiagCounter = require(script.Parent.Parent.FireEvent.fireDiagCounter)
local DiagEventList = require(script.Parent.DiagEventList)
local EventStreamEventList = require(script.Parent.EventStreamEventList)
local Types = require(script.Parent.Parent.FireEvent.Types)

return function(data)
	local fn = fireEventStream({
		eventStreamImpl = data.analytics.EventStream,
		eventList = EventStreamEventList,
		loggerImpl = data.loggerImpl,
		infoForAllEvents = data.infoForAllEvents,
	})
	local fn2 = fireDiagCounter({
		diagImpl = data.analytics.Diag,
		eventList = DiagEventList,
		loggerImpl = data.loggerImpl,
	})

	return function(key, p): DateTime
		if EventStreamEventList[key] then
			fn(key, p)
		end

		if DiagEventList[key] then
			fn2(key)
		end

		return DateTime.now()
	end
end