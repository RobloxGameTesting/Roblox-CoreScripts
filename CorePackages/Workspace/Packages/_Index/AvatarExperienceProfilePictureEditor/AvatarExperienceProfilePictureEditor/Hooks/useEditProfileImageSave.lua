local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local React = require(parent.React)
local FFlagEditProfileFramesEnabled = require(parent.SharedFlags).FFlagEditProfileFramesEnabled

local editProfileImageHelpers = require(AvatarExperienceProfilePictureEditor.Utils.editProfileImageHelpers)
local saveEditProfileImage = require(AvatarExperienceProfilePictureEditor.Utils.saveEditProfileImage)
local showEditProfileImageToast = require(AvatarExperienceProfilePictureEditor.Utils.showEditProfileImageToast)
local EditProfileImageAnalytics = require(AvatarExperienceProfilePictureEditor.Analytics.EditProfileImageAnalytics)
local Enums = require(AvatarExperienceProfilePictureEditor.Common.Enums)

local function useEditProfileImageSave(data)
	local isSaving, setIsSaving = React.useState(false)

	local resetTransientState = React.useCallback(function()
		setIsSaving(false)
	end, {})

	local onSave = React.useCallback(
		function()
			if isSaving then
				return
			end
			setIsSaving(true)

			local savePayloadForActiveView = editProfileImageHelpers.buildSavePayloadForActiveView(data.activeView, {
				selectedEmoteId = data.selectedEmoteId,
				savedEmoteAssetId = data.savedEmoteAssetId,
				selectedFrameId = if data.showFrames then data.selectedFrameId else nil,
				showFrames = data.showFrames,
			})
			local v = {
				emoteAssetId = savePayloadForActiveView.emoteAssetId,
				profileFrameAssetId = savePayloadForActiveView.profileFrameAssetId,
				cameraDistanceScale = data.distanceScale,
				cameraYRotDeg = data.yRotDeg,
				fieldOfViewDeg = data.cutoutFieldOfViewDeg,
				localUserId = data.localUserId,
			}
			local onClose = data.onClose
			local onSaveSuccess = data.onSaveSuccess
			local titleBackAvailable = data.titleBackAvailable

			task.spawn(function()
				local result = saveEditProfileImage(v)
				setIsSaving(false)

				if not result then
					EditProfileImageAnalytics.logSave({
						mode = data.mode,
						emoteAssetId = savePayloadForActiveView.emoteAssetId,
						frameAssetId = savePayloadForActiveView.profileFrameAssetId,
						isPlusSubscriber = data.isPlusSubscriber,
						result = "failure",
					})
					showEditProfileImageToast.showSaveFailureToast(data.dispatch)
					return
				end

				EditProfileImageAnalytics.logSave({
					mode = data.mode,
					emoteAssetId = savePayloadForActiveView.emoteAssetId,
					frameAssetId = savePayloadForActiveView.profileFrameAssetId,
					isPlusSubscriber = data.isPlusSubscriber,
					result = "success",
				})

				local postSaveAction = editProfileImageHelpers.resolvePostSaveAction({
					framesFeatureEnabled = FFlagEditProfileFramesEnabled,
					hasOnTitleBack = titleBackAvailable,
					hasOnSaveSuccess = onSaveSuccess ~= nil,
				})
				if postSaveAction == "returnToCombined" then
					data.onReturnToCombined()
				elseif postSaveAction == "exitWithSuccessCallback" and onSaveSuccess then
					onSaveSuccess()
				else
					onClose()
				end
			end)
		end,
		{
			isSaving,
			data.mode,
			data.activeView,
			data.titleBackAvailable,
			data.selectedEmoteId,
			data.savedEmoteAssetId,
			data.selectedFrameId,
			data.showFrames,
			data.distanceScale,
			data.yRotDeg,
			data.cutoutFieldOfViewDeg,
			data.localUserId,
			data.isPlusSubscriber,
			data.dispatch,
			data.onReturnToCombined,
			data.onClose,
			data.onSaveSuccess,
		}
	)

	return {
		isSaving = isSaving,
		onSave = onSave,
		resetTransientState = resetTransientState,
	}
end

return useEditProfileImageSave