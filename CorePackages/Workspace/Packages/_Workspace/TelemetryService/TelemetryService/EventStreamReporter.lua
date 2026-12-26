local EventStreamReporter = {}
EventStreamReporter.__index = EventStreamReporter

function EventStreamReporter.new(reporter)
	local self = {
		_reporter = reporter,
		_isEnabled = true,
	}
	setmetatable(self, EventStreamReporter)

	return self
end

function EventStreamReporter:setEnabled(isEnabled: boolean)
	self._isEnabled = isEnabled
end

function EventStreamReporter:sendTelemetryEvent(value: string, eventName: string, options)
	options = options or {}

	assert(type(value) == "string", "Expected eventContext to be a string")
	assert(type(eventName) == "string", "Expected eventName to be a string")
	assert(type(options) == "table", "Expected additionalArgs to be a table")
	assert(self._isEnabled, "This reporting service is disabled")

	self._reporter:logRobloxTelemetryEvent({
		eventName = eventName,
		backends = { "EventIngest" },
		throttlingPercentage = 10000,
	}, { Enum.TelemetryStandardizedField.AddSessionInfo }, options, value)
end

return EventStreamReporter