local parent = script.Parent.Parent
local parent2 = parent.Parent

local SocialLuaAnalytics = require(parent2.SocialLuaAnalytics)

local fireDiagCounter = SocialLuaAnalytics.Analytics.FireEvent.fireDiagCounter
local fireEventStream = SocialLuaAnalytics.Analytics.FireEvent.fireEventStream
local fireTelemetry = SocialLuaAnalytics.Analytics.FireEvent.fireTelemetry

local DiagActionList = require(script.Parent.DiagActionList)
local EventNames = require(script.Parent.EventNames)
local EventStreamActionList = require(script.Parent.EventStreamActionList)
local TelemetryActionList = require(script.Parent.TelemetryActionList)

return function(p)
	local fn = fireEventStream({
		eventStreamImpl = p.analytics.EventStream,
		eventList = EventStreamActionList,
		infoForAllEvents = p.infoForAllEvents,
	})

	local fn2 = fireDiagCounter({
		diagImpl = p.analytics.Diag,
		eventList = DiagActionList,
	})

	local fn3 = fireTelemetry({
		telemetryImpl = p.analytics.Telemetry,
		eventList = TelemetryActionList,
	})

	return function(key, p)
		if DiagActionList[key] then
			fn2(key)
		end

		if TelemetryActionList[key] then
			fn3(key, p)
		end

		if EventStreamActionList[key] then
			fn(key, p)
		end
	end
end