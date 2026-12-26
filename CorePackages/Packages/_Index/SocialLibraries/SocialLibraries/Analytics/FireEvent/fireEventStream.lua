local parent = script.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local llama = dependencies.llama
local Types = require(script.Parent.Types)
local toStringAdditionalArgs = require(script.Parent.toStringAdditionalArgs)
local getEventInfo = require(script.Parent.getEventInfo)
local optionallyLog = require(script.Parent.optionallyLog)
local compose = require(script.Parent.Parent.Parent.RoduxTools.compose)
local isEnum = require(script.Parent.Parent.Parent.Utils.isEnum)

local function fn(additionalInfo) -- 1 equivalent call inferred from this helper
	return llama.Dictionary.map(additionalInfo or {}, function(option)
		if isEnum(option) then
			return option.rawValue()
		end

		return option
	end)
end

local function fn2(p, formatRulesForAdditionalInfo)
	if not p or not formatRulesForAdditionalInfo then
		return {}
	end

	return llama.Dictionary.map(p, function(p, key)
		local fn3 = formatRulesForAdditionalInfo[key]
		if fn3 then
			return if type(fn3) == "function" then fn3(p) else p
		end
		return llama.None
	end)
end

local function fn3(data): string
	return string.format(
		"context: (%s), eventName: (%s), additionalInfo: (%s)",
		data.context,
		data.eventType,
		toStringAdditionalArgs(data.additionalInfo)
	)
end

local function fn4(eventStreamImpl) -- 1 equivalent call inferred from this helper
	return function(data)
		eventStreamImpl:setRBXEventStream(data.context, data.eventType, data.additionalInfo)

		return data
	end
end

return function(data)
	local eventInfo = getEventInfo(data.eventList)

	return function(p, p2)
		local result = eventInfo(p)

		compose(optionallyLog(data.loggerImpl, fn3), fn4(data.eventStreamImpl))({ -- inferred equivalent call
			context = result.context.rawValue(),
			eventType = result.eventType.rawValue(),
			additionalInfo = llama.Dictionary.join(
				data.infoForAllEvents or {},
				fn(result.additionalInfo), -- inferred equivalent call
				fn2(p2, result.formatRulesForAdditionalInfo)
			),
		})

		return p, p2
	end
end