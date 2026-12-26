local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local React = require(parent.React)
local FFlagEditProfileFramesEnabled = require(parent.SharedFlags).FFlagEditProfileFramesEnabled

local Enums = require(AvatarExperienceProfilePictureEditor.Common.Enums)
local editProfileImageHelpers = require(AvatarExperienceProfilePictureEditor.Utils.editProfileImageHelpers)

local function useEditProfileImageNavigation(p)
	local activeView, setActiveView = React.useState((editProfileImageHelpers.getInitialActiveView(p.mode)))
	local onTitleBack = editProfileImageHelpers.hasOnTitleBack(activeView, p.mode)
	local isFramesOnly = FFlagEditProfileFramesEnabled
		and activeView == "frames"
		and p.mode == Enums.EditProfileImageMode.FramesOnly

	local onExpandEmotes = React.useCallback(function()
		setActiveView("emotes")
	end, {})
	local onExpandFrames = React.useCallback(function()
		setActiveView("frames")
	end, {})
	local onReturnToCombined = React.useCallback(function()
		setActiveView("combined")
	end, {})

	return {
		activeView = activeView,
		isFramesOnlyEntry = isFramesOnly,
		titleBackAvailable = onTitleBack,
		onExpandEmotes = onExpandEmotes,
		onExpandFrames = onExpandFrames,
		onReturnToCombined = onReturnToCombined,
		onTitleBack = if onTitleBack then onReturnToCombined else nil,
	}
end

return useEditProfileImageNavigation