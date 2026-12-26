local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local ExperienceStateCaptureService = game:GetService("ExperienceStateCaptureService")

local Constants = require(AbuseReportMenu.Components.Constants)
local isInSelectInSceneReportMenuOverrideList = require(AbuseReportMenu.Utility.isInSelectInSceneReportMenuOverrideList)

local inSelectInSceneReportMenuOverrideList = false
task.defer(function()
	inSelectInSceneReportMenuOverrideList = isInSelectInSceneReportMenuOverrideList()
end)

return function(callback): boolean
	if not game:GetEngineFeature("SafetyServiceCaptureModeReportProp") then
		return false
	end

	if not game:GetEngineFeature("CaptureModeEnabled") then
		return false
	end

	if game:GetEngineFeature("ExperienceStateCaptureMinMemEnabled") then
		if not ExperienceStateCaptureService:CanEnterCaptureMode() then
			callback({
				type = Constants.AnalyticsActions.SetMemoryRequirementMet,
				memoryRequirementMet = 0,
			})
			return false
		end
		callback({
			type = Constants.AnalyticsActions.SetMemoryRequirementMet,
			memoryRequirementMet = 1,
		})
	end

	if not game:GetEngineFeature("ExperienceStateCaptureHiddenSelection") then
		return false
	end

	if inSelectInSceneReportMenuOverrideList then
		return true
	end

	return true
end