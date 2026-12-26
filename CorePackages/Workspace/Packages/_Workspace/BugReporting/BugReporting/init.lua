local BugReporterEventReceiver = require(script.BugReporterEventReceiver)
local BugReporterModalContainer = require(script.BugReporterModalContainer)
local BugReporterTypes = require(script.BugReporterTypes)

local FFlagInAppBugReporterReportMenuEntry = require(script.Parent.SharedFlags).FFlagInAppBugReporterReportMenuEntry

return {
	BugReporterEventReceiver = BugReporterEventReceiver,
	BugReporterInExpApp = if FFlagInAppBugReporterReportMenuEntry then require(script.BugReporterInExpApp) else nil,

	GetInExpBugReportStore =
		if FFlagInAppBugReporterReportMenuEntry then require(script.Stores.GetInExpBugReportStore) else nil,

	isInAppFeedbackAbuseReportEnabled = require(script.isInAppFeedbackAbuseReportEnabled),
	BugReporterModalContainer = BugReporterModalContainer,
	["jest.config"] = script["jest.config"],
}