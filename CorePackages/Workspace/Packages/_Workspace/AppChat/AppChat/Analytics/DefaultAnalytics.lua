local DefaultAnalytics = {}

function DefaultAnalytics.fireAnalyticsEvent(a, b)
	return a, b
end
function DefaultAnalytics.updateInfoForAllEvents(p)
	return p
end
function DefaultAnalytics.getInfoForAllEvents()
	return { analyticsTag = "DefaultAnalytics" }
end

return DefaultAnalytics