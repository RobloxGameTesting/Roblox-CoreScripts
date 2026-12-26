local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Responsive = require(parent.Responsive)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local chatTypes = require(script.Parent.chatTypes)
local FFlagBuildChatAttachPhotos = require(BuildExperience.Flags.FFlagBuildChatAttachPhotos)

local FIntBuildChatTextAttachmentMaxUtf16CodeUnits = require(BuildExperience.Flags.FIntBuildChatTextAttachmentMaxUtf16CodeUnits)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local useLocalizedFileSize = require(BuildExperience.utils.useLocalizedFileSize)

local dict = {
	NotSupported = LocalizationStrings.CHAT_ATTACHMENT_FILE_TYPES_NOT_SUPPORTED,
	TooLarge = LocalizationStrings.CHAT_ATTACHMENT_FILES_EXCEED_SIZE_LIMIT,
	LoadFailed = LocalizationStrings.CHAT_ATTACHMENTS_LOAD_FAILED,
	UploadFailed = LocalizationStrings.CHAT_IMAGE_UPLOAD_FAILED_CLICK_RETRY,
	ModerationTimedOut = LocalizationStrings.CHAT_IMAGE_UPLOAD_FAILED_CLICK_RETRY,
	Rejected = LocalizationStrings.CHAT_IMAGE_MOD_REJECTED,
}

local CHAT_IMAGE_UPLOAD_FAILED_TAP_RETRYs = {
	UploadFailed = LocalizationStrings.CHAT_IMAGE_UPLOAD_FAILED_TAP_RETRY,
	ModerationTimedOut = LocalizationStrings.CHAT_IMAGE_UPLOAD_FAILED_TAP_RETRY,
}

local function useAttachmentLoadErrorText(key, p: number?)
	local isTouch = if FFlagBuildChatAttachPhotos then Responsive.usePreferredInput() == Responsive.Input.Touch else nil

	local CHAT_IMAGE_UPLOAD_FAILED_TAP_RETRY
	if key ~= nil then
		CHAT_IMAGE_UPLOAD_FAILED_TAP_RETRY = (if FFlagBuildChatAttachPhotos and isTouch then CHAT_IMAGE_UPLOAD_FAILED_TAP_RETRYs[key] else nil)
			or dict[key]
	end

	local size = useLocalizedFileSize(
		if FFlagBuildChatAttachPhotos and p ~= nil then p else FIntBuildChatTextAttachmentMaxUtf16CodeUnits
	)

	local localization = useLocalization({
		errorText = if CHAT_IMAGE_UPLOAD_FAILED_TAP_RETRY ~= nil
			then { CHAT_IMAGE_UPLOAD_FAILED_TAP_RETRY, size = size }
			else nil,
	})
	return localization.errorText
end

return useAttachmentLoadErrorText