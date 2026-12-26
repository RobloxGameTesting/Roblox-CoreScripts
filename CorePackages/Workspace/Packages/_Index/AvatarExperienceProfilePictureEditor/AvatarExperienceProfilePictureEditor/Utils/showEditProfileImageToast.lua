local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local ToastRodux = require(parent.ToastRodux)
local TextKeys = require(AvatarExperienceProfilePictureEditor.Common.TextKeys)

local ToastType = ToastRodux.Enums.ToastType
local SetCurrentToastMessage = ToastRodux.Actions.SetCurrentToastMessage

local currentToastMessage = {
	toastMessage = "Feature.Profile.Heading.ProfilePictureSaved",
	isLocalized = false,
	toastType = ToastType.SuccessConfirmation,
}

local currentToastMessage2 = {
	toastMessage = TextKeys.SaveFailed,
	isLocalized = false,
	toastType = ToastType.NetworkingError,
}

local function showSaveSuccessToast(callback)
	callback(SetCurrentToastMessage(currentToastMessage))
end

local function showSaveFailureToast(callback)
	callback(SetCurrentToastMessage(currentToastMessage2))
end

return {
	showSaveSuccessToast = showSaveSuccessToast,
	showSaveFailureToast = showSaveFailureToast,
}