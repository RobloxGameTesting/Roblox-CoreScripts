local TelemetryService = game:GetService("TelemetryService")

local SessionWithErrorReporter = {}
SessionWithErrorReporter.__index = SessionWithErrorReporter

function SessionWithErrorReporter.new(eventConfig, reportingInterval: number?)
	local self = setmetatable({
		_eventConfig = eventConfig,
		_lastReportedTimestampBySeverity = {},

		_reportingInterval = reportingInterval or 300,

		_lastReportedEventBySeverity = {},
	}, SessionWithErrorReporter)

	self._lastReportedTimestampBySeverity.NO_SEVERITY = nil
	self._lastReportedEventBySeverity.NO_SEVERITY = nil

	return self
end

function SessionWithErrorReporter:getCurrentTimeStamp(): number
	return os.time()
end

function SessionWithErrorReporter:reportEvent(count: number, customFields, tag_severity: string?)
	local flag = false
	local currentTimeStamp = self:getCurrentTimeStamp()
	local tag_severity2 = tag_severity or "NO_SEVERITY"

	local entry = self._lastReportedTimestampBySeverity[tag_severity2]
	if entry == nil or currentTimeStamp - entry >= self._reportingInterval then
		flag = true
	end

	if flag then
		if tag_severity ~= nil then
			if customFields == nil then
				customFields = { tag_severity = tag_severity }
			elseif type(customFields) == "table" then
				customFields.tag_severity = tag_severity
			end
		end

		TelemetryService:LogCounter(self._eventConfig, { customFields = customFields }, count or 1)

		self._lastReportedTimestampBySeverity[tag_severity2] = currentTimeStamp
		self._lastReportedEventBySeverity[tag_severity2] = {
			count = count,
			customFields = customFields,
		}
	end
end

return SessionWithErrorReporter