local BugReporting = script:FindFirstAncestor("BugReporting")
local parent = BugReporting.Parent

local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusRoot = FocusNavigationUtils.FocusRoot

local BugReporterInExpContainer = require(script.Parent.BugReporterInExpContainer)
local BugReporterInExpResultModal = require(script.Parent.BugReporterInExpResultModal)
local GetInExpBugReportStore = require(script.Parent.Stores.GetInExpBugReportStore)

local function BugReporterInExpApp()
	local result = GetInExpBugReportStore(false)
	local reportId = result.useReportId()
	local result2 = result.useResult()

	local content
	if reportId ~= nil then
		content = React.createElement(BugReporterInExpContainer, {
			key = tostring(reportId),
			onClose = result.close,
			onReportComplete = result.showResult,
		})
	elseif result2 ~= nil then
		content = React.createElement(BugReporterInExpResultModal, {
			succeeded = result2 == "succeeded",
			onClose = result.dismissResult,
		})
	end

	if content == nil then
		return nil
	end

	return React.createElement(FocusRoot, {
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
		isIsolated = true,
		isAutoFocusRoot = true,
	}, { Content = content })
end

return BugReporterInExpApp