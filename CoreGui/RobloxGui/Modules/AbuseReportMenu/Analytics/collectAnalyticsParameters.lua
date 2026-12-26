local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local Types = require(AbuseReportMenu.Components.Types)
local CorePackages = game:GetService("CorePackages")
local Cryo = require(CorePackages.Packages.Cryo)
local Constants = require(AbuseReportMenu.Components.Constants)
local ReportAnythingAnalytics = require(AbuseReportMenu.ReportAnything.Utility.ReportAnythingAnalytics)
local AbuseReportBuilder = require(AbuseReportMenu.ReportAnything.Utility.AbuseReportBuilder)

local function fn(data, p, p2)
	local rounded = math.floor(workspace:GetServerTimeNow() * 1000)
	local timeSpentMs = 0
	if data.menuOpenedUnixTimestampMilliseconds > 0 then
		timeSpentMs = math.floor(rounded - data.menuOpenedUnixTimestampMilliseconds)
	end

	local interpretAnnotations = AbuseReportBuilder.interpretAnnotations(p)

	local v = {
		placeId = game.PlaceId,
		isPortraitMode = data.isPortraitMode,
		viewportSizeX = data.viewportSizeX,
		viewportSizeY = data.viewportSizeY,
		timeSpentMs = timeSpentMs,
		experiencePersonChangeCount = data.experiencePersonChangeCount,
		typeofabuseChangeCount = data.typeofabuseChangeCount,
		personChangeCount = data.personChangeCount,
		reasonChangeCount = data.reasonChangeCount,
		captureSceneCount = data.captureSceneCount,

		reasonSelection = data.reasonSelection,
		commentAdded = data.commentAdded,
		experiencePersonSelection = data.experiencePersonSelection,

		annotationFinalCount = #p.annotationPoints,
		avatarFinalCount = #interpretAnnotations,

		interactionType = if data.isSubmissionCompleted then 1 else 2,

		typeofabuseSelection = data.typeofabuseSelection,
		memoryRequirementMet = data.memoryRequirementMet,
		preselectedAbuseSelection = data.preselectedAbuseSelection,
	}

	v = Cryo.Dictionary.join(v, p2)
	return v
end

local function forPersonReport(data, p, p2)
	local result = fn(data, p, p2)
	local typeofabuseSelection
	local inferredTypeofabuseSelection = Constants.AnalyticsAbuseMethods.Chat

	for typeofabuseSelection2, v in pairs(Constants.AbuseMethodToAnalyticsMapping) do
		if typeofabuseSelection2 == data.typeofabuseSelection then
			typeofabuseSelection = v
			inferredTypeofabuseSelection = v
		end
	end

	result.typeofabuseSelection = typeofabuseSelection
	result.inferredTypeofabuseSelection = inferredTypeofabuseSelection

	return result
end

local function forExperienceReport(data, p, p2)
	local result = fn(data, p, p2)

	result.typeofabuseSelection = Constants.AnalyticsAbuseMethods.Game
	result.inferredTypeofabuseSelection = Constants.AnalyticsAbuseMethods.Game

	return result
end

return {
	forPersonReport = forPersonReport,
	forExperienceReport = forExperienceReport,
}