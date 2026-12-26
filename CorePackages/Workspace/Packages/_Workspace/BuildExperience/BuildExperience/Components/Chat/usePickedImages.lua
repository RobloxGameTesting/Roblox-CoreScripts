local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local getRemainingImageAttachments = require(BuildExperience.Chat.getRemainingImageAttachments)
local getPhotoAttachmentFlow = require(BuildExperience.FilePicker.getPhotoAttachmentFlow)
local isMacPlatform = require(BuildExperience.FilePicker.isMacPlatform)
local usePickFiles = require(script.Parent.usePickFiles)
local FFlagBuildChatPickMacPhotosFromFiles = require(BuildExperience.Flags.FFlagBuildChatPickMacPhotosFromFiles)
local FFlagBuildChatCapturesMaxImagesMessage = require(BuildExperience.Flags.FFlagBuildChatCapturesMaxImagesMessage)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)

local v = {
	Source = "Library",
	MediaTypes = { "Image" },
}

local dict = {
	Uncompressed = {
		Source = "Files",
		Extensions = { "png", "jpg", "jpeg" },
		MimeTypes = { "image/png", "image/jpeg" },
	},
	Compressed = {
		Source = "Files",
		Extensions = { "png", "jpg", "jpeg", "webp" },
		MimeTypes = { "image/png", "image/jpeg", "image/webp" },
	},
}

local function getPickerOptions()
	local photoAttachmentFlow = getPhotoAttachmentFlow()
	return if photoAttachmentFlow ~= nil and isMacPlatform() then dict[photoAttachmentFlow] else v
end

local function usePickedImages(data)
	local hasPhotoAttachmentFlow = React.useMemo(function()
		return getPhotoAttachmentFlow() ~= nil
	end, {})

	local pickerOptions = if FFlagBuildChatPickMacPhotosFromFiles then React.useMemo(getPickerOptions, {}) else v

	return usePickFiles({
		pickerOptions = pickerOptions,
		remainingCount = getRemainingImageAttachments(data.images),
		onAddPickedFiles = if hasPhotoAttachmentFlow then data.onAddPickedImages else nil,
		onPickAtLimit = if FFlagBuildChatCapturesMaxImagesMessage then data.onPickAtLimit else nil,
		onPickFinished = if FFlagBuildChatAttachmentTelemetry then data.onPickFinished else nil,
	})
end

return usePickedImages