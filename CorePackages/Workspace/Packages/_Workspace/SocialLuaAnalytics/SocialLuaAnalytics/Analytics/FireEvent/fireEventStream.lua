local parent = script.Parent.Parent.Parent

local parent2 = parent.Parent
local dependencies = require(parent.dependencies)

local llama = dependencies.llama
local Types = require(script.Parent.Parent.Types)
local toStringAdditionalArgs = require(script.Parent.toStringAdditionalArgs)
local getEventInfo = require(script.Parent.getEventInfo)
local optionallyLog = require(script.Parent.optionallyLog)
local isEnum = require(script.Parent.Parent.Parent.Utils.isEnum)

local Dash = require(parent2.Dash)
local FFlagPymkCarouselExtendProps = require(parent2.SharedFlags).FFlagPymkCarouselExtendProps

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

local function fn4(eventStreamImpl, shouldUseSendEventDeferred: boolean?) -- 1 equivalent call inferred from this helper
	return function(data)
		if shouldUseSendEventDeferred then
			eventStreamImpl:sendEventDeferred(data.context, data.eventType, data.additionalInfo)
		else
			eventStreamImpl:setRBXEventStream(data.context, data.eventType, data.additionalInfo)
		end

		return data
	end
end

return function(data)
	local eventInfo = getEventInfo(data.eventList)

	return function(p, p2)
		local result = eventInfo(p)

		local v
		if data.getInfoForAllEvents then
			v = data.getInfoForAllEvents()
		else
			v = data.infoForAllEvents
		end

		Dash.pipe(
			fn4(data.eventStreamImpl, data.shouldUseSendEventDeferred), -- inferred equivalent call
			optionallyLog(data.loggerImpl, fn3)
		)({
			context = if FFlagPymkCarouselExtendProps and data.context then data.context else result.context,
			eventType = result.eventType,
			additionalInfo = llama.Dictionary.join(
				v or {},
				fn(result.additionalInfo), -- inferred equivalent call
				fn2(p2, result.formatRulesForAdditionalInfo)
			),
		})

		return p, p2
	end
end