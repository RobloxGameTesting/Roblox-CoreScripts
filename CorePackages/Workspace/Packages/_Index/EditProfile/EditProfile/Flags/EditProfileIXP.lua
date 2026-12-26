local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local RoactAppExperiment = require(parent.RoactAppExperiment)
local getFStringSelfProfileView = require(parent.SharedFlags).getFStringSelfProfileView

local useUserExperiment = RoactAppExperiment.useUserExperiment
local FFlagEditProfileSetupNewExperimentFlow = require(script.Parent.FFlagEditProfileSetupNewExperimentFlow)

local defineFastString = game:DefineFastString("EditProfileExperimentKey", "can_view_edit_profile")

local function isExperimentEnabled(options): boolean
	options = options or {}
	local fStringSelfProfileView = getFStringSelfProfileView()
	local option = options[fStringSelfProfileView] or {}

	if FFlagEditProfileSetupNewExperimentFlow then
		return option[defineFastString] == true
	end
	return option.can_view_edit_profile == true
end

return {
	isExperimentEnabled = isExperimentEnabled,
	useIsExperimentEnabled = function(p)
		return useUserExperiment(
			{ getFStringSelfProfileView() },
			isExperimentEnabled,
			if p then p.isExposureEnabled else nil
		)
	end,
}