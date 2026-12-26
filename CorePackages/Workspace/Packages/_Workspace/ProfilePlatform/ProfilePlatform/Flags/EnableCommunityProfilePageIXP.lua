local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")

local fFlagIsSetupEnabled = game:DefineFastFlag("EnableCommunityProfilePageIXPSetupEnabled_v4", false)

local defineFastFlag = game:DefineFastFlag("EnableCommunityProfilePageIXPEnabledForAll", false)

local enableCommunityProfilePageExperimentLayer = game:DefineFastString(
	"EnableCommunityProfilePageExperimentLayer",
	"Social.CommunityProfileView"
)

local IXPService = game:GetService("IXPService")

local parent = ProfilePlatform.Parent
local useUserExperiment = require(parent.RoactAppExperiment).useUserExperiment

local function isFeatureActive(options)
	options = options or {}
	local option = options[enableCommunityProfilePageExperimentLayer] or {}

	return defineFastFlag or option.enableCommunityProfilePage == true
end

return {
	EnableCommunityProfilePageExperimentLayer = enableCommunityProfilePageExperimentLayer,
	FFlagIsSetupEnabled = fFlagIsSetupEnabled,
	isFeatureActive = isFeatureActive,
	useIsFeatureActive = function(p)
		return useUserExperiment(
			{ enableCommunityProfilePageExperimentLayer },
			isFeatureActive,
			if p then p.isExposureEnabled else nil
		)
	end,
	logExposure = function()
		IXPService:LogUserLayerExposure(enableCommunityProfilePageExperimentLayer)
	end,
}