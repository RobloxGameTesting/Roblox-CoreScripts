local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local Types = require(AbuseReportMenu.Components.Types)
local CorePackages = game:GetService("CorePackages")
local Constants = require(AbuseReportMenu.Components.Constants)
local ReportTypes = Constants.ReportTypes

local EventIngestService = game:GetService("EventIngestService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local ReportAnythingAnalytics = require(AbuseReportMenu.ReportAnything.Utility.ReportAnythingAnalytics)
local eventIngest = require(CorePackages.Workspace.Packages.Analytics).AnalyticsReporters.EventIngest
local analytics = require(CorePackages.Workspace.Packages.Analytics).Analytics.new(RbxAnalyticsService)
local ReportAbuseAnalytics = require(AbuseReportMenu.Analytics.ReportAbuseAnalytics)
local collectAnalyticsParameters = require(AbuseReportMenu.Analytics.collectAnalyticsParameters)

local reportAbuseAnalytics = ReportAbuseAnalytics.new(
	eventIngest.new(EventIngestService),
	analytics.Diag,
	ReportAbuseAnalytics.MenuContexts.NewMenu
)

local function createCleanup(p, callback, callback2, p2: string)
	return function(p3, callback3)
		if not p.menuEverShown then
			return
		end

		local v
		if p2 == ReportTypes.Person then
			v = collectAnalyticsParameters.forPersonReport(
				p,
				p3,
				ReportAnythingAnalytics.getAccumulatedParameters()
			)
		else
			v = collectAnalyticsParameters.forExperienceReport(
				p,
				p3,
				ReportAnythingAnalytics.getAccumulatedParameters()
			)
		end

		reportAbuseAnalytics:reportInGameAbuseReportInteraction(v)

		callback3({ type = Constants.ReportAnythingActions.ClearAnnotationFlowProperties })
		callback({ type = Constants.AnalyticsActions.Reset })
		ReportAnythingAnalytics.clear()
		callback2(nil)
		reportAbuseAnalytics:endAbuseReportSession()
	end
end

return createCleanup