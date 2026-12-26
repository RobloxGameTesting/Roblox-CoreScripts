local ExperienceStateCaptureService = game:GetService("ExperienceStateCaptureService")
local IXPService = game:GetService("IXPService")

local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local SharedFlags = require(parent.SharedFlags)

local FStringReportMenuIXPLayer = SharedFlags.FStringReportMenuIXPLayer
local FStringSelectInSceneIXPField = SharedFlags.FStringSelectInSceneIXPField

local function isInSelectInSceneExperiment() -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return IXPService:GetUserLayerVariables(FStringReportMenuIXPLayer)
	end)
	if not success or not result or result[FStringSelectInSceneIXPField] == nil then
		return false
	end

	IXPService:LogUserLayerExposure(FStringReportMenuIXPLayer)
	return result[FStringSelectInSceneIXPField]
end

local function getIsInExpSceneSelectionAvailable()
	if not game:GetEngineFeature("SafetyServiceCaptureModeReportProp") then
		return false
	end
	if not game:GetEngineFeature("CaptureModeEnabled") then
		return false
	end
	if not game:GetEngineFeature("ExperienceStateCaptureHiddenSelection") then
		return false
	end
	if
		game:GetEngineFeature("ExperienceStateCaptureMinMemEnabled")
		and not ExperienceStateCaptureService:CanEnterCaptureMode()
	then
		return false
	end
	return isInSelectInSceneExperiment() -- inferred equivalent call
end

return getIsInExpSceneSelectionAvailable