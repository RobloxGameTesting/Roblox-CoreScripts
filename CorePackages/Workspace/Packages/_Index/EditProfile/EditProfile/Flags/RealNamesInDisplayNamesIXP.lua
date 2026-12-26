local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local RoactAppExperiment = require(parent.RoactAppExperiment)

local defineFastString = game:DefineFastString("RealNamesInDisplayNamesIXP_v1", "Social.DisplayNameSetting")

local defineFastString2 = game:DefineFastString("RealNamesInDisplayNamesExperimentDefinition", "can_see_real_names")
local defineFastFlag = game:DefineFastFlag("RealNamesInDisplayNamesEnabledForAll", false)

local useUserExperiment = RoactAppExperiment.useUserExperiment

local function isExperimentEnabled(options): boolean
	if defineFastFlag then
		return true
	end

	options = options or {}
	local option = options[defineFastString] or {}

	return option[defineFastString2] == true
end

return {
	isExperimentEnabled = isExperimentEnabled,
	useIsExperimentEnabled = function(p)
		return useUserExperiment({ defineFastString }, isExperimentEnabled, p.isExposureEnabled)
	end,
}