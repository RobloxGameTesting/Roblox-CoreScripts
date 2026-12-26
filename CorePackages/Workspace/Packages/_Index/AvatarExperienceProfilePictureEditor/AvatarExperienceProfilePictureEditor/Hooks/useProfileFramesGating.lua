local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local computeProfileFramesGating = require(AvatarExperienceProfilePictureEditor.Utils.computeProfileFramesGating)
local getProfileFrameAmpAccess = require(AvatarExperienceProfilePictureEditor.Utils.getProfileFrameAmpAccess)

local FFlagEditProfileFramesEnabled = SharedFlags.FFlagEditProfileFramesEnabled

local function useProfileFramesGating()
	local FFlagEditProfileFramesEnabled2 = FFlagEditProfileFramesEnabled
	local plusPurchasingBlocked = useAppPolicy(function(p)
		return p.getDisableBlackbirdEntrypoints()
	end)

	local state, setState = React.useState(nil)
	local isAmpLoading, setIsAmpLoading = React.useState(false)

	local refetchAmpAccess = React.useCallback(function()
		if not FFlagEditProfileFramesEnabled2 then
			setState(nil)
			setIsAmpLoading(false)
			return
		end

		setIsAmpLoading(true)
		setState(getProfileFrameAmpAccess())
		setIsAmpLoading(false)
	end, { FFlagEditProfileFramesEnabled2 })

	React.useEffect(function()
		refetchAmpAccess()
	end, { refetchAmpAccess })

	local access = if state then state.access else nil
	local hasError = if state then state.hasError else false
	local granted = if access then access.granted else false
	local canUpsell = if access then access.canUpsell else false

	local profileFramesGating = computeProfileFramesGating(
		FFlagEditProfileFramesEnabled2,
		plusPurchasingBlocked,
		granted,
		canUpsell,
		hasError
	)

	return {
		shouldShowFrames = profileFramesGating.shouldShowFrames,
		shouldShowUpsell = profileFramesGating.shouldShowUpsell,
		canEquipFrame = profileFramesGating.canEquipFrame,
		ampAccessError = profileFramesGating.ampAccessError,
		plusPurchasingBlocked = plusPurchasingBlocked,
		ampAccess = access,
		isAmpLoading = isAmpLoading,
		refetchAmpAccess = refetchAmpAccess,
	}
end

return useProfileFramesGating