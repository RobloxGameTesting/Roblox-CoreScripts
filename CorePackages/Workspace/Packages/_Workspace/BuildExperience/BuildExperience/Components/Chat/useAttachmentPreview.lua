local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local ChatImageAttachmentPreviewSheet = require(script.Parent.ChatImageAttachmentPreviewSheet)
local ChatTextAttachmentPreviewSheet = require(script.Parent.ChatTextAttachmentPreviewSheet)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildChatPreviewImages = require(BuildExperience.Flags.FFlagBuildChatPreviewImages)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local attachmentTelemetry = require(BuildExperience.Telemetry.attachmentTelemetry)
local getAttachmentEventParameters = require(BuildExperience.Telemetry.getAttachmentEventParameters)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local ChatSessionTelemetryGranularityContext = if FFlagBuildChatAttachmentTelemetry
	then require(BuildExperience.Chat.ChatSessionTelemetryGranularityContext)
	else nil

local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local pastedTextAttachment = require(BuildExperience.Chat.pastedTextAttachment)
local pickedTextFileAttachment = require(BuildExperience.Chat.pickedTextFileAttachment)
local getChatImageContent = require(BuildExperience.Chat.getChatImageContent)
local releaseFocusedTextBox = require(BuildExperience.utils.releaseFocusedTextBox)

local function createTextPreview(sheetId: string, title: string, text: string) -- 2 equivalent calls inferred from this helper
	return {
		sheetId = sheetId,
		renderSheet = function(onClose, testId: string)
			return React.createElement(ChatTextAttachmentPreviewSheet, {
				text = text,
				title = title,
				onClose = onClose,
				testId = testId,
			})
		end,
	}
end

local function createImagePreview(image, aspectRatio: number?) -- 1 equivalent call inferred from this helper
	return {
		sheetId = "ImagePreview",
		renderSheet = function(onClose, testId: string)
			return React.createElement(ChatImageAttachmentPreviewSheet, {
				image = image,
				aspectRatio = aspectRatio,
				onClose = onClose,
				testId = testId,
			})
		end,
	}
end

local function createOpenPreview(preview, setState, callback) -- 2 equivalent calls inferred from this helper
	if preview == nil then
		return nil
	end
	return function()
		releaseFocusedTextBox()
		setState(preview)
		if FFlagBuildChatAttachmentTelemetry and callback ~= nil then
			callback()
		end
	end
end

local function logsPreviewOpen(p, chatSessionTelemetryGranularity, callback) -- 2 equivalent calls inferred from this helper
	if p ~= nil then
		return function()
			attachmentTelemetry.get().logPreviewOpen(
				if chatSessionTelemetryGranularity ~= nil then chatSessionTelemetryGranularity() else {},
				callback(),
				p
			)
		end
	end
	return nil
end

local function useAttachmentPreview(p: string, p2)
	local state, setState = React.useState(nil)
	local localization = useLocalization({
		pastedTextTitle = LocalizationStrings.CHAT_PASTED_TEXT_TITLE,
	})

	local chatSessionTelemetryGranularity =
		if FFlagBuildChatAttachmentTelemetry then React.useContext(ChatSessionTelemetryGranularityContext) else nil

	local function getOpenPreview(p)
		local pastedText = pastedTextAttachment.getPastedText(p)
		local fileName = pickedTextFileAttachment.getFileName(p)
		local textPreview = if pastedText ~= nil
			then createTextPreview("PastedTextPreview", localization.pastedTextTitle, pastedText) -- inferred equivalent call
			elseif fileName ~= nil and p.type == "resource"
			then createTextPreview("PickedFilePreview", fileName, p.resource.text) -- inferred equivalent call
			else nil

		if FFlagBuildChatPreviewImages then
			return createOpenPreview( -- inferred equivalent call
				textPreview,
				setState,
				if FFlagBuildChatAttachmentTelemetry then logsPreviewOpen( -- inferred equivalent call
					p2,
					chatSessionTelemetryGranularity,
					function()
						return getAttachmentEventParameters.forResource(p)
					end
				) else nil
			)
		elseif textPreview ~= nil then
			return function()
				releaseFocusedTextBox()
				setState(textPreview)
			end
		end
		return nil
	end

	local getOpenImagePreview = if FFlagBuildChatPreviewImages
		then function(p)
			local chatImageContent = getChatImageContent(p)

			return createOpenPreview( -- inferred equivalent call
				if chatImageContent ~= nil then createImagePreview(chatImageContent, p.aspectRatio) else nil, -- inferred equivalent call
				setState,
				if FFlagBuildChatAttachmentTelemetry then logsPreviewOpen( -- inferred equivalent call
					p2,
					chatSessionTelemetryGranularity,
					function()
						return getAttachmentEventParameters.forImage(p)
					end
				) else nil
			)
		end
		else nil

	return {
		getOpenPreview = getOpenPreview,
		getOpenImagePreview = getOpenImagePreview,
		sheet = if state ~= nil
			then state.renderSheet(function()
				setState(nil)
			end, `{p}.{state.sheetId}`)
			else nil,
	}
end

return useAttachmentPreview