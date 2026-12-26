local types = require(script.Parent.types)

local currentReporter

local UnreadStoreTelemetry = {}

function UnreadStoreTelemetry.setReporter(reporter)
	currentReporter = reporter
end

function UnreadStoreTelemetry.reportAck(p)
	if currentReporter ~= nil then
		task.spawn(currentReporter.ack, p)
	end
end

function UnreadStoreTelemetry.reportRefresh(p)
	if currentReporter ~= nil then
		task.spawn(currentReporter.refresh, p)
	end
end

return UnreadStoreTelemetry