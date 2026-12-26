local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")
local parent = SocialLuaAnalytics.Parent

local Cryo = require(parent.Cryo)

local createFireEvent = require(SocialLuaAnalytics.Analytics.FireEvent.createFireEvent)

local Types = require(script.Parent.Parent.Types)

local function AnalyticsFactory(data)
	local infoForAllEvents = data.infoForAllEvents or {}

	local function updateInfoForAllEvents(p)
		infoForAllEvents = Cryo.Dictionary.join(infoForAllEvents, p)
		return infoForAllEvents
	end

	local function getInfoForAllEvents()
		return infoForAllEvents
	end

	local fireAnalyticsEvent = createFireEvent({
		EventStream = data.eventLists.EventStream,
		Diag = data.eventLists.Diag,
		Telemetry = data.eventLists.Telemetry,
	})({
		analytics = {
			EventStream = data.analyticsImpl.EventStream,
			Diag = data.analyticsImpl.Diag,
			Telemetry = data.analyticsImpl.Telemetry,
		},
		getInfoForAllEvents = getInfoForAllEvents,
		loggerImpl = data.loggerImpl,
	})

	return {
		fireAnalyticsEvent = fireAnalyticsEvent,
		updateInfoForAllEvents = updateInfoForAllEvents,
		getInfoForAllEvents = getInfoForAllEvents,
	}
end

return AnalyticsFactory