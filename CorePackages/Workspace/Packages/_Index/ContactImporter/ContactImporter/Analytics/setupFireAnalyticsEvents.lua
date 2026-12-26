local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local SocialLuaAnalytics = dependencies.SocialLuaAnalytics

local EventNames = require(script.Parent.Enums.EventNames)
local fireReportStats = require(script.Parent.fireReportStats)
local fireEventStream = SocialLuaAnalytics.Analytics.FireEvent.fireEventStream
local fireDiagCounter = SocialLuaAnalytics.Analytics.FireEvent.fireDiagCounter
local AnalyticsEvents = require(script.Parent.AnalyticsEvents)
local DiagEvents = require(script.Parent.DiagEvents)

return function(data)
	local fn = fireEventStream({
		eventStreamImpl = if data.analytics then data.analytics.EventStream else data.eventStreamImpl,
		eventList = AnalyticsEvents,
		infoForAllEvents = data.defaultAnalyticsInfo,
	})

	local fn2 = fireDiagCounter({
		diagImpl = if data.analytics then data.analytics.Diag else data.diag,
		eventList = DiagEvents,
	})

	local fn3 = fireReportStats({
		diagImpl = if data.analytics then data.analytics.Diag else data.diag,
		eventList = DiagEvents,
	})

	return function(key, p)
		if DiagEvents[key] then
			if key == EventNames.ContactImportingTime then
				fn3(EventNames.ContactImportingTime, p)
			else
				fn2(key)
			end
		end

		if AnalyticsEvents[key] then
			fn(key, p)
		end
	end
end