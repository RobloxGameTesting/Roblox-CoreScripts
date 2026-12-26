local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local Cryo = require(parent.Cryo)

local standardizedFields = {
	Enum.TelemetryStandardizedField.AddSessionInfo,
	Enum.TelemetryStandardizedField.AddOsInfo,
}

local function defaultFormatCounter(_, data) -- 1 equivalent call inferred from this helper
	return {
		placement = data.placement,
		entryPoint = data.entryPoint,
		hasActiveParty = data.currentSquadId ~= nil,
	}
end
local function namedCounterConfigurationAndFormat(p: string, callback)
	return {
		type = SocialLuaAnalytics.Analytics.Enums.SupportedTelemetryBackends.RobloxTelemetryCounter,
		overrideName = function(): string
			return p
		end,
		format = function(value, data)
			return Cryo.Dictionary.join(defaultFormatCounter(nil, data), callback(value, data)) -- inferred equivalent call
		end,
		throttlingThousandths = nil,
	}
end
local function namedCounterConfigurationNoEmittedInfo(p: string)
	return namedCounterConfigurationAndFormat(p, function(_, _)
		return {}
	end)
end

local function defaultFormatStat(_, data) -- 1 equivalent call inferred from this helper
	return {
		placement = data.placement,
		entryPoint = data.entryPoint,
		hasActiveParty = data.currentSquadId ~= nil,
	}
end
local function namedStatConfigurationAndFormat(p: string, callback)
	return {
		type = SocialLuaAnalytics.Analytics.Enums.SupportedTelemetryBackends.RobloxTelemetryStat,
		overrideName = function(): string
			return p
		end,
		format = function(value, data)
			return Cryo.Dictionary.join(defaultFormatStat(nil, data), callback(value, data)) -- inferred equivalent call
		end,
		throttlingThousandths = nil,
	}
end

local function defaultEventIngestFormat(_, p) -- 1 equivalent call inferred from this helper
	return p
end
local function eventIngestWithFormatFunction(callback)
	return {
		type = SocialLuaAnalytics.Analytics.Enums.SupportedTelemetryBackends.EventIngest,
		standardizedFields = standardizedFields,
		format = function(value, p)
			return Cryo.Dictionary.join(
				defaultEventIngestFormat(nil, p), -- inferred equivalent call
				callback(value, p)
			)
		end,
		overrideName = nil,
		throttlingThousandths = nil,
	}
end
local result = eventIngestWithFormatFunction(
	function(_, _)
		return {}
	end
)

return {
	namedCounterConfigurationAndFormat = namedCounterConfigurationAndFormat,
	namedCounterConfigurationNoEmittedInfo = namedCounterConfigurationNoEmittedInfo,
	namedStatConfigurationAndFormat = namedStatConfigurationAndFormat,
	eventIngestWithFormatFunction = eventIngestWithFormatFunction,
	EVENT_INGEST_NO_EMITTED_INFO = result,
	STANDARDIZED_FIELDS = standardizedFields,
}