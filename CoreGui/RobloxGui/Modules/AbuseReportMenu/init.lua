local LegacyAbuseReportMenu = require(script.Components.LegacyAbuseReportMenu)
local AbuseReportMenu = require(script.V2.AbuseReportMenu)
local ReportAbuseAnalytics = require(script.Analytics.ReportAbuseAnalytics)

return {
	LegacyAbuseReportMenu = LegacyAbuseReportMenu,
	AbuseReportMenuV2 = AbuseReportMenu,
	ReportAbuseAnalytics = ReportAbuseAnalytics,
	["jest.config"] = script["jest.config"],
}