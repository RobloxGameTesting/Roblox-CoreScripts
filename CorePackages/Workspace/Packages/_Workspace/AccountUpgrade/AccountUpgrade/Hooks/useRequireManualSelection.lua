local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local useBrowserTrackerExperiment = require(parent.RoactAppExperiment).useBrowserTrackerExperiment
local AppBtidLayers = require(parent.ExperimentLayers).AppBtidLayers
local SharedFlags = require(parent.SharedFlags)

local resolveBirthdaySelectVariant = require(parent.AuthSignup).Util.resolveBirthdaySelectVariant

local GetFFlagSignUpBirthdayPickerRequireManualSelection = SharedFlags.GetFFlagSignUpBirthdayPickerRequireManualSelection

local GetFIntSignUpBirthdayPickerManualSelectVariantOverride = SharedFlags.GetFIntSignUpBirthdayPickerManualSelectVariantOverride

local function useRequireManualSelection()
	local browserTrackerExperiment = useBrowserTrackerExperiment({ AppBtidLayers.SignupLayer }, function(bySignupLayer)
		local v = bySignupLayer[AppBtidLayers.SignupLayer] or {}

		return { birthdayManualSelectVariant = v.birthdayManualSelectVariant }
	end, false)

	return resolveBirthdaySelectVariant(
		GetFFlagSignUpBirthdayPickerRequireManualSelection(),
		GetFIntSignUpBirthdayPickerManualSelectVariantOverride(),
		browserTrackerExperiment.birthdayManualSelectVariant
	)
end

return useRequireManualSelection