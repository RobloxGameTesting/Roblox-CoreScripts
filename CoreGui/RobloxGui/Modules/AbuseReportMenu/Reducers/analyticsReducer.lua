local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local CorePackages = game:GetService("CorePackages")
local Types = require(AbuseReportMenu.Components.Types)
local Constants = require(AbuseReportMenu.Components.Constants)
local Cryo = require(CorePackages.Packages.Cryo)

local AnalyticsActions = Constants.AnalyticsActions

local nones = {
	typeofabuseSelection = Cryo.None,
	reasonSelection = Cryo.None,
}

local function analyticsReducer(p, data)
	local v = table.clone(p)
	local kind = data.type

	if kind == AnalyticsActions.Reset then
		local menuEverShown = v.menuEverShown
		v = Constants.AnalyticsInitialState
		v.menuEverShown = menuEverShown
	elseif kind == AnalyticsActions.SetMenuOpenedTimestamp then
		v.menuEverShown = true
		v.menuOpenedUnixTimestampMilliseconds = data.timestamp
	elseif kind == AnalyticsActions.IncrementExperiencePersonChanged then
		v.experiencePersonChangeCount += 1
	elseif kind == AnalyticsActions.IncrementTypeofabuseChanged then
		v.typeofabuseChangeCount += 1
	elseif kind == AnalyticsActions.IncrementPersonChanged then
		v.personChangeCount += 1
	elseif kind == AnalyticsActions.IncrementReasonChanged then
		v.reasonChangeCount += 1
	elseif kind == AnalyticsActions.IncrementCaptureScene then
		v.captureSceneCount += 1
	elseif kind == AnalyticsActions.SetViewportInformation then
		v.viewportSizeX = data.viewportSizeX
		v.viewportSizeY = data.viewportSizeY
		v.isPortraitMode = data.viewportSizeX < data.viewportSizeY
	elseif kind == AnalyticsActions.SetMemoryRequirementMet then
		v.memoryRequirementMet = data.memoryRequirementMet
	elseif kind == AnalyticsActions.SetSubmissionCompleted then
		v.isSubmissionCompleted = true
	elseif kind == AnalyticsActions.SetTypeOfAbuseSelection then
		v.typeofabuseSelection = data.selection
	elseif kind == AnalyticsActions.SetPreselectedAbuseSelection then
		v.preselectedAbuseSelection = data.selection
	elseif kind == AnalyticsActions.SetReasonSelection then
		v.reasonSelection = data.selection
	elseif kind == AnalyticsActions.SetCommentAdded then
		v.commentAdded = data.commentAdded
	elseif kind == AnalyticsActions.SwitchToExperienceInitialSelections then
		v = Cryo.Dictionary.join(v, nones, Constants.AnalyticsExpeirenceInitialSelections)
	elseif kind == AnalyticsActions.SwitchToPersonInitialSelections then
		v = Cryo.Dictionary.join(v, nones, Constants.AnalyticsPersonInitialSelections)
	end

	return v
end

return analyticsReducer