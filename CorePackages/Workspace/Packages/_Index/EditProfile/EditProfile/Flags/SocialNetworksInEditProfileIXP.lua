game:DefineFastFlag("SocialNetworksInEditProfileIXPSetupEnabled_v6", false)
game:DefineFastFlag("SocialNetworksInEditProfileIXPEnabled", false)

local defineFastString = game:DefineFastString("SocialNetworksEditProfileIXPLayer", "Social.EditProfilePage")

local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local RoactAppExperiment = require(parent.RoactAppExperiment)
local useUserExperiment = RoactAppExperiment.useUserExperiment

local variants = {
	Control = "control",
	VisibilityLast = "visibilityLast",
	VisibilityFirst = "visibilityFirst",
}

local function GetFFlagSocialNetworksInEditProfileIXPSetupEnabled()
	return game:GetFastFlag("SocialNetworksInEditProfileIXPSetupEnabled_v6")
end

local function GetFFlagSocialNetworksInEditProfileIXPEnabled() -- 1 equivalent call inferred from this helper
	return game:GetFastFlag("SocialNetworksInEditProfileIXPEnabled")
end

local function getExperimentVariant(options)
	if not GetFFlagSocialNetworksInEditProfileIXPEnabled() then -- inferred equivalent call
		return nil
	end

	options = options or {}
	local option = options[defineFastString] or {}

	return option.editSocialNetworks or variants.Control
end

return {
	GetFFlagSocialNetworksInEditProfileIXPSetupEnabled = GetFFlagSocialNetworksInEditProfileIXPSetupEnabled,
	getExperimentVariant = getExperimentVariant,
	useGetExperimentVariant = function(p)
		return useUserExperiment({ defineFastString }, getExperimentVariant, p.isExposureEnabled)
	end,
	Variants = variants,
}