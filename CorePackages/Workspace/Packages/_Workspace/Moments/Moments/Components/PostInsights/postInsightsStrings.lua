local v = table.freeze({ analytics = "Feature.Moments.Action.Analytics" })

local v2 = table.freeze({
	title = "Feature.Moments.PostInsights.Stats",
	overview = "Feature.Moments.Label.Overview",
	engagement = "Feature.Moments.Label.Engagement",
	totalViews = "Feature.Moments.Label.TotalViews",
	averageWatchTime = "Feature.Moments.Label.AverageWatchTime",
	averageCompletion = "Feature.Moments.Label.AverageCompletion",
	gameJoinConversion = "Feature.Moments.Label.GameJoinConversion",
	totalReactions = "Feature.Moments.Label.TotalReactions",
})

local v3 = table.freeze({
	title = "Feature.Moments.Tooltip.PostInsightsTitle",
	text = "Feature.Moments.Tooltip.PostInsightsBody",
})

return table.freeze({
	MENU_KEYS = v,
	PAGE_KEYS = v2,
	TOOLTIP_KEYS = v3,
	DURATION_SECONDS_KEY = "Feature.Moments.Label.DurationSeconds",
	PERCENT_KEY = "Feature.Build.Analytics.Percent",
	POSTED_ON_DATE_KEY = "Feature.Moments.Label.PostedOnDate",
})