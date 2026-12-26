local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local analyticsService = require(GenericAbuseReporting.BeduiV2.Analytics.analyticsService)

local context = React.createContext(nil)

local function AbuseReportAnalyticsProvider(props)
	return React.createElement(context.Provider, { value = props.analytics }, props.children)
end

local function useAbuseReportAnalytics()
	local context2 = React.useContext(context)

	if not context2 then
		error(
			"Invalid use of `useAbuseReportAnalytics` hook. Ensure your component has an ancestor wrapped in `AbuseReportAnalyticsProvider`"
		)
	end

	return context2
end

local function useOptionalAbuseReportAnalytics()
	return React.useContext(context)
end

return {
	AbuseReportAnalyticsContext = context,
	AbuseReportAnalyticsProvider = AbuseReportAnalyticsProvider,
	useAbuseReportAnalytics = useAbuseReportAnalytics,
	useOptionalAbuseReportAnalytics = useOptionalAbuseReportAnalytics,
}