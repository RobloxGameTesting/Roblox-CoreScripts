local parent = script.Parent
local parent2 = parent.Parent

local MessageBus = require(parent2.MessageBus)
local messageBus = MessageBus.MessageBus
local t = require(parent2.t)
local ArgCheck = require(parent2.ArgCheck)

local LoggingProtocolTypes = require(parent.LoggingProtocolTypes)
local AppCommonLib = require(parent2.AppCommonLib)
local callOnce = AppCommonLib.callOnce
local callOncePerDM = require(parent.callOncePerDM)
local Signal = AppCommonLib.Signal

local telemetryBackends = {
	UNSPECIFIED = "UNSPECIFIED",
	EventIngest = "EventIngest",
	Points = "Points",
	EphemeralCounter = "EphemeralCounter",
	EphemeralStat = "EphemeralStat",
	Counter = "RobloxTelemetryCounter",
	Stats = "RobloxTelemetryStat",
}

local standardizedFields = {
	addPlaceId = Enum.TelemetryStandardizedField.AddPlaceId,
	addUniverseId = Enum.TelemetryStandardizedField.AddUniverseId,
	addPlaceInstanceId = Enum.TelemetryStandardizedField.AddPlaceInstanceId,
	addOsInfo = Enum.TelemetryStandardizedField.AddOsInfo,
	addPlaySessionId = Enum.TelemetryStandardizedField.AddPlaySessionId,
	addSessionInfo = Enum.TelemetryStandardizedField.AddSessionInfo,
}

local dict = {
	[Enum.TelemetryStandardizedField.AddPlaceId] = "addPlaceId",
	[Enum.TelemetryStandardizedField.AddUniverseId] = "addUniverseId",
	[Enum.TelemetryStandardizedField.AddPlaceInstanceId] = "addPlaceInstanceId",
	[Enum.TelemetryStandardizedField.AddOsInfo] = "addOSInfo",
	[Enum.TelemetryStandardizedField.AddPlaySessionId] = "addPlaySessionId",
	[Enum.TelemetryStandardizedField.AddSessionInfo] = "addSessionInfo",
}

local function toWireNames(items)
	if items == nil then
		return nil
	end

	local result = {}

	for _, item in items do
		local v = if type(item) == "string" then item else dict[item]
		if v then
			table.insert(result, v)
		end
	end
	return result
end

local validateParams = t.strictInterface({
	eventName = t.string,
	timestamp = t.optional(t.number),
	metadata = t.optional(t.keys(t.string)),
})

local LoggingProtocol = {
	TelemetryBackends = telemetryBackends,
	StandardizedFields = standardizedFields,
	LOG_EVENT_WITH_TIMESTAMP_DESCRIPTOR = {
		fid = messageBus.getMessageId("Telemetry", "logEventWithTimestamp"),
		validateParams = validateParams,
	},
	GET_TIMESTAMP_DESCRIPTOR = {
		fid = messageBus.getMessageId("Telemetry", "getTimestamp"),
		validateParams = t.table,
	},
	LOG_EVENT_FROM_LUA_DESCRIPTOR = {
		fid = messageBus.getMessageId("Telemetry", "logEventFromLua"),
		validateParams = t.interface({
			eventType = t.string,
			config = t.optional(t.strictInterface({
				eventName = t.string,
				backends = t.array(t.valueOf(telemetryBackends)),
				throttlingPercentage = t.optional(t.number),
				lastUpdated = t.optional(t.array(t.integer)),
				description = t.optional(t.string),
				links = t.optional(t.string),
			})),
			data = t.optional(t.table),
		}),
	},
}
LoggingProtocol.__index = LoggingProtocol

function LoggingProtocol.new(messageBus2)
	local self = {
		messageBus = messageBus2 or messageBus,
		durationLoggerSignal = Signal.new(),
	}
	setmetatable(self, LoggingProtocol)
	return self
end

function LoggingProtocol:setDurationLoggerListener(onDurationLogger)
	return self.durationLoggerSignal:connect(onDurationLogger)
end

function LoggingProtocol:logEventWithTimestamp(eventName: string, timestamp: number, metadata)
	ArgCheck.isType(eventName, "string", "eventName")
	ArgCheck.isType(timestamp, "number", "timestamp")
	local v = {
		eventName = eventName,
		timestamp = timestamp,
		metadata = metadata,
	}
	self.messageBus.call(self.LOG_EVENT_WITH_TIMESTAMP_DESCRIPTOR, v)
	self.durationLoggerSignal:fire(eventName)
end

function LoggingProtocol:logEvent(eventName: string, metadata)
	ArgCheck.isType(eventName, "string", "eventName")
	self:logEventWithTimestamp(eventName, 0, metadata)
end

function LoggingProtocol:logEventOnce(eventName: string, metadata)
	ArgCheck.isType(eventName, "string", "eventName")
	local defineFastFlag = game:DefineFastFlag("LuaAppSendTTIEventsPerDM", false)
	if defineFastFlag then
		callOncePerDM(string.format("logging_protocol_key-%s", eventName), function()
			self:logEvent(eventName, metadata)
		end)
	else
		callOnce(string.format("logging_protocol_key-%s", eventName), function()
			self:logEvent(eventName, metadata)
		end)
	end
end

function LoggingProtocol:getTimestamp()
	return self.messageBus.call(self.GET_TIMESTAMP_DESCRIPTOR, {})
end

function LoggingProtocol:logRobloxTelemetryCounter(config, incrementValue: number?, customFields)
	local v = {
		eventType = "RobloxTelemetryCounter",
		config = config,
		data = if incrementValue then {
				incrementValue = incrementValue,
				customFields = customFields,
			}
			elseif customFields then { customFields = customFields }
			else nil,
	}

	self.messageBus.call(self.LOG_EVENT_FROM_LUA_DESCRIPTOR, v)
end

function LoggingProtocol:logRobloxTelemetryStat(config, statValue: number, customFields)
	local v = {
		eventType = "RobloxTelemetryStat",
		config = config,
		data = {
			statValue = statValue,
			customFields = customFields,
		},
	}
	self.messageBus.call(self.LOG_EVENT_FROM_LUA_DESCRIPTOR, v)
end

function LoggingProtocol:logRobloxTelemetryEvent(config, items, customFields, eventContext: string?)
	local v = {
		eventType = "RobloxTelemetry",
		config = config,
		data = {
			standardizedFields = toWireNames(items),
			customFields = customFields,
			eventContext = eventContext,
		},
	}
	self.messageBus.call(self.LOG_EVENT_FROM_LUA_DESCRIPTOR, v)
end

function LoggingProtocol:logEphemeralCounterEvent(config, incrementValue: number?)
	local v = {
		eventType = "EphemeralCounter",
		config = config,
		data = if incrementValue then { incrementValue = incrementValue } else nil,
	}

	self.messageBus.call(self.LOG_EVENT_FROM_LUA_DESCRIPTOR, v)
end

function LoggingProtocol:logEphemeralStatEvent(config, statValue: number)
	local v = {
		eventType = "EphemeralStat",
		config = config,
		data = { statValue = statValue },
	}

	self.messageBus.call(self.LOG_EVENT_FROM_LUA_DESCRIPTOR, v)
end

LoggingProtocol.default = LoggingProtocol.new()

return LoggingProtocol