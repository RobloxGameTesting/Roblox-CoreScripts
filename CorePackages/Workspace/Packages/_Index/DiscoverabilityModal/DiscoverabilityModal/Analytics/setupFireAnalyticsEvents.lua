local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local SocialLuaAnalytics = dependencies.SocialLuaAnalytics

local DiagEvents = require(script.Parent.DiagEvents)
local fireEventStream = SocialLuaAnalytics.Analytics.FireEvent.fireEventStream
local fireDiagCounter = SocialLuaAnalytics.Analytics.FireEvent.fireDiagCounter
local AnalyticsEvents = require(script.Parent.AnalyticsEvents)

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

	return function(p, p2)
		fn2(p)
		fn(p, p2)
	end
end