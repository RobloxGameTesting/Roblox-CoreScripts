local BuildExperience = script:FindFirstAncestor("BuildExperience")

local chatTypes = require(BuildExperience.Chat.chatTypes)
local getRemainingResourceAttachments = require(BuildExperience.Chat.getRemainingResourceAttachments)
local getTextFilePickerExtensions = require(BuildExperience.FilePicker.getTextFilePickerExtensions)
local usePickFiles = require(script.Parent.usePickFiles)

local FFlagBuildChatPickAnyTextFileType = require(BuildExperience.Flags.FFlagBuildChatPickAnyTextFileType)

local FFlagBuildChatTextFilePickerExtraExtensions = require(BuildExperience.Flags.FFlagBuildChatTextFilePickerExtraExtensions)
local FFlagBuildChatCapturesMaxImagesMessage = require(BuildExperience.Flags.FFlagBuildChatCapturesMaxImagesMessage)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)

local pickerOptions = {
	Source = "Files",
	Extensions = if FFlagBuildChatTextFilePickerExtraExtensions
		then getTextFilePickerExtensions(game:GetService("UserInputService"):GetPlatform())
		else { "txt", "md" },

	MimeTypes = if FFlagBuildChatPickAnyTextFileType
		then { "text/*", "application/json", "application/xml", "application/x-yaml" }
		else { "text/plain", "text/markdown" },
}

local function usePickedTextFiles(data)
	return usePickFiles({
		pickerOptions = pickerOptions,
		remainingCount = getRemainingResourceAttachments(data.resourceAttachments),
		onAddPickedFiles = data.onAddPickedTextFiles,
		onPickAtLimit = if FFlagBuildChatCapturesMaxImagesMessage then data.onPickAtLimit else nil,
		onPickFinished = if FFlagBuildChatAttachmentTelemetry then data.onPickFinished else nil,
	})
end

return usePickedTextFiles