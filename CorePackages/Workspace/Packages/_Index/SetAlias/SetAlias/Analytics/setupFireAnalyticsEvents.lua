local parent = script.Parent.Parent

local dependencies = require(parent.dependencies)
local SocialLuaAnalytics = dependencies.SocialLuaAnalytics

local TelemetryActionList = require(script.Parent.TelemetryActionList)
local DiagActionList = require(script.Parent.DiagActionList)
local EventStreamActionList = require(script.Parent.EventStreamActionList)
local AnalyticsFactory = SocialLuaAnalytics.Analytics.AnalyticsFactory

return function(p)
	return AnalyticsFactory.setUpAnalyticsFactory({
		eventLists = {
			EventStream = EventStreamActionList,
			Diag = DiagActionList,
			Telemetry = TelemetryActionList,
		},
		analyticsImpl = p.analytics,
	})(p).fireAnalyticsEvent
end