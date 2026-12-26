local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local getChatImageContent = require(BuildExperience.Chat.getChatImageContent)
local getImageAttachmentStatus = require(BuildExperience.Chat.getImageAttachmentStatus)
local FFlagBuildChatAttachPhotos = require(BuildExperience.Flags.FFlagBuildChatAttachPhotos)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local FFlagBuildChatCompactMessageAttachments = require(BuildExperience.Flags.FFlagBuildChatCompactMessageAttachments)
local FFlagBuildChatPreviewImages = require(BuildExperience.Flags.FFlagBuildChatPreviewImages)
local ChatAttachmentTileStatus = require(script.Parent.ChatAttachmentTileStatus)
local ImageTile = require(script.Parent.ImageTile)

local byUploadStatus = {
	uploading = ChatAttachmentTileStatus.Loading,
	uploaded = ChatAttachmentTileStatus.Ready,
	failed = ChatAttachmentTileStatus.Error,
}

local function CaptureTile(props)
	local image = props.image

	local status
	if FFlagBuildChatAttachmentTelemetry then
		status = getImageAttachmentStatus(image)
	elseif image.uploadStatus == nil then
		status = ChatAttachmentTileStatus.Ready
	else
		status = byUploadStatus[image.uploadStatus]
	end
	if status == nil then
		error(`CaptureTile cannot show uploadStatus {image.uploadStatus}`)
	end

	local image2
	if FFlagBuildChatAttachPhotos or FFlagBuildChatCompactMessageAttachments then
		image2 = getChatImageContent(image)
	elseif typeof(image.capture) == "Object" then
		image2 = Content.fromObject(image.capture)
	else
		image2 = image.uri
	end

	if image2 == nil and (not FFlagBuildChatAttachPhotos or status == ChatAttachmentTileStatus.Ready) then
		error("CaptureTile needs a capture object or a uri")
	end

	return React.createElement(ImageTile, {
		image = image2,
		imageAspectRatio = if FFlagBuildChatAttachPhotos then image.aspectRatio else nil,
		status = status,
		onActivated = if FFlagBuildChatPreviewImages then props.onActivated else nil,
		onRetry = props.onRetry,
		onRemove = props.onRemove,
		LayoutOrder = props.LayoutOrder,
		testId = props.testId or "CaptureTile",
	})
end

return CaptureTile