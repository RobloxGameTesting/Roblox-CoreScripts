local AvatarExperienceSave = script:FindFirstAncestor("AvatarExperienceSave")

local parent = AvatarExperienceSave.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)

local SlotBasedEditorAnalytics = AvatarExperienceAnalytics.Surfaces.SlotBasedEditorAnalytics

local SaveStatusEnum = require(AvatarExperienceSave.Enums.SaveStatusEnum)

local useAvatarSaveContext = require(AvatarExperienceSave.Context.useAvatarSaveContext)
local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute

local function useSaveButtonProps()
	local avatarRoute = useAvatarRoute()
	local avatarSaveContext = useAvatarSaveContext()

	local getSaveEligibilityStatusSignal = avatarSaveContext.getSaveEligibilityStatusSignal
	local trySaveAvatar = avatarSaveContext.trySaveAvatar

	local signalState = SignalsReact.useSignalState(getSaveEligibilityStatusSignal)

	local disabled = React.useMemo(function()
		return signalState ~= SaveStatusEnum.Eligible or avatarRoute.isOverlayVisible
	end, { signalState, avatarRoute.isOverlayVisible })

	local onActivated = React.useCallback(function()
		if not disabled and trySaveAvatar then
			trySaveAvatar()
			SlotBasedEditorAnalytics.trackSaveClick()
		end
	end, { disabled, trySaveAvatar })

	return {
		disabled = disabled,
		onActivated = onActivated,
	}
end

return useSaveButtonProps