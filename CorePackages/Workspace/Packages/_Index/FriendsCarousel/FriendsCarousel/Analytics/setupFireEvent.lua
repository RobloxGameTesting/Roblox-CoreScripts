local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local SocialLuaAnalytics = dependencies.SocialLuaAnalytics

local DiagActionList = require(script.Parent.DiagActionList)
local fireEventStream = SocialLuaAnalytics.Analytics.FireEvent.fireEventStream
local fireDiagCounter = SocialLuaAnalytics.Analytics.FireEvent.fireDiagCounter
local EventStreamActionList = require(script.Parent.EventStreamActionList)
local AnalyticsService = dependencies.AnalyticsService

return function(p)
	local fn = fireEventStream({
		eventStreamImpl = p.analytics.EventStream,
		eventList = EventStreamActionList,
		infoForAllEvents = p.infoForAllEvents,
	})

	local fn2 = fireDiagCounter({
		diagImpl = if not p.analytics.Diag then AnalyticsService.Diag else p.analytics.Diag,
		eventList = DiagActionList,
	})

	return function(key, p)
		if fn2 and DiagActionList[key] then
			fn2(key)
		end

		return fn(key, p)
	end
end