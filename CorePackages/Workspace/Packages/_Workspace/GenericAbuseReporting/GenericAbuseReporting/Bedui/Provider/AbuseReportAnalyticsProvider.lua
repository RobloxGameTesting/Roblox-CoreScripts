local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local AbuseReportAnalyticsContext = require(GenericAbuseReporting.Bedui.Provider.AbuseReportAnalyticsContext)
local AbuseVector = require(GenericAbuseReporting.Enums.AbuseVector)
local BeduiAnalytics = require(GenericAbuseReporting.Bedui.Utils.BeduiAnalytics)

local function AbuseReportAnalyticsProvider(props)
	local isReportSubmitted, setIsReportSubmitted = React.useState(false)

	return React.createElement(AbuseReportAnalyticsContext.Provider, {
		value = {
			abuseVector = props.abuseVector,
			isReportSubmitted = isReportSubmitted,
			setIsReportSubmitted = setIsReportSubmitted,
		},
	}, props.children)
end

return AbuseReportAnalyticsProvider