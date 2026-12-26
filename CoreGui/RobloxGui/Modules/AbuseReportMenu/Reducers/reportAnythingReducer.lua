local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local Types = require(AbuseReportMenu.Components.Types)
local Constants = require(AbuseReportMenu.Components.Constants)

local ReportAnythingActions = Constants.ReportAnythingActions

local function reportAnythingReducer(p, data)
	local clone = table.clone(p)
	local kind = data.type

	if kind == ReportAnythingActions.ClearAll then
		clone = Constants.ReportAnythingInitialState
	elseif kind == ReportAnythingActions.ClearAnnotationFlowProperties then
		clone.annotationPoints = {}
		clone.attachCompleted = false
		clone.annotationPageSeen = false
		clone.annotationOptionSeen = false
	elseif kind == ReportAnythingActions.SetScreenshotId then
		clone.screenshotId = data.screenshotId
	elseif kind == ReportAnythingActions.SetScreenshotContentId then
		clone.screenshotContentId = data.screenshotContentId
	elseif kind == ReportAnythingActions.SetAnnotationPoints then
		clone.annotationPoints = data.annotationPoints
		clone.annotationPageSeen = true
		clone.annotationOptionSeen = true
	elseif kind == ReportAnythingActions.SetIdentificationResults then
		clone.identificationResults = data.identificationResults
	elseif kind == ReportAnythingActions.CompleteAttachment then
		clone.attachCompleted = true
	elseif kind == ReportAnythingActions.SetAnnotationCircleRadius then
		clone.annotationCircleRadius = data.radius
	elseif kind == ReportAnythingActions.SetAnnotationAreaDimensions then
		clone.annotationAreaWidth = data.width
		clone.annotationAreaHeight = data.height
	elseif kind == ReportAnythingActions.SetAnnotationOptionSeen then
		clone.annotationOptionSeen = true
	end

	return clone
end

return reportAnythingReducer