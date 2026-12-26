local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local Constants = require(InExperienceSideSheet.Common.Constants)
local FFlagPioneerLeaveLogsOut = require(parent.SharedFlags).FFlagPioneerLeaveLogsOut
local FFlagPioneerLogoutButtonLabel = require(InExperienceSideSheet.Flags).FFlagPioneerLogoutButtonLabel

local function getPioneerLeaveButtonKey(flag: boolean)
	if flag and not FFlagPioneerLeaveLogsOut then
		return Constants.LocalizationKeys.QuitButton
	elseif FFlagPioneerLogoutButtonLabel and flag and FFlagPioneerLeaveLogsOut then
		return Constants.LocalizationKeys.LogoutButton
	end
	return "CoreScripts.InGameMenu.LeaveGame"
end

local function getPioneerLeaveConfirmationKey(flag: boolean)
	if flag and not FFlagPioneerLeaveLogsOut then
		return Constants.LocalizationKeys.QuitConfirmation
	elseif FFlagPioneerLogoutButtonLabel and flag and FFlagPioneerLeaveLogsOut then
		return Constants.LocalizationKeys.LogoutConfirmation
	end
	return "CoreScripts.InGameMenu.Prompt.ConfirmLeaveGame"
end

return {
	getPioneerLeaveButtonKey = getPioneerLeaveButtonKey,
	getPioneerLeaveConfirmationKey = getPioneerLeaveConfirmationKey,
}