local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildExperienceLibrary = require(parent.SharedFlags).FFlagBuildExperienceLibrary

local FFlagBuildExperienceInertResourceAttachmentChip = require(BuildExperience.Flags.FFlagBuildExperienceInertResourceAttachmentChip)
local FFlagBuildChatPasteAsAttachment = require(BuildExperience.Flags.FFlagBuildChatPasteAsAttachment)
local FFlagBuildChatAttachmentsInComposer = require(BuildExperience.Flags.FFlagBuildChatAttachmentsInComposer)
local FFlagBuildChatAttachTextFiles = require(BuildExperience.Flags.FFlagBuildChatAttachTextFiles)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local FFlagBuildChatCompactMessageAttachments = require(BuildExperience.Flags.FFlagBuildChatCompactMessageAttachments)
local FFlagBuildChatResourceAttachmentTiles = require(BuildExperience.Flags.FFlagBuildChatResourceAttachmentTiles)
local FFlagBuildLibraryAttachPhotosAndFiles = require(BuildExperience.Flags.FFlagBuildLibraryAttachPhotosAndFiles)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local pastedTextAttachment = require(BuildExperience.Chat.pastedTextAttachment)
local pickedTextFileAttachment = require(BuildExperience.Chat.pickedTextFileAttachment)
local getResourceAttachmentStatus = require(BuildExperience.Chat.getResourceAttachmentStatus)
local PastedTextTile = require(script.Parent.ChatAttachmentTile.PastedTextTile)
local ResourceTile = require(script.Parent.ChatAttachmentTile.ResourceTile)
local TextFileTile = require(script.Parent.ChatAttachmentTile.TextFileTile)
local ChatTextAttachmentPreviewSheet = require(script.Parent.ChatTextAttachmentPreviewSheet)
local releaseFocusedTextBox = require(BuildExperience.utils.releaseFocusedTextBox)
local useAttachmentPreview = require(script.Parent.useAttachmentPreview)
local attachmentTelemetry = require(BuildExperience.Telemetry.attachmentTelemetry)

local Chip = Foundation.Chip
local View = Foundation.View

local ChipSize = Foundation.Enums.ChipSize
local ChipVariant = Foundation.Enums.ChipVariant

local function ChatResourceAttachmentList(props)
	local elements = {}
	local testId = props.testId or "ChatResourceAttachmentList"
	local isSingleRow = FFlagBuildChatAttachmentsInComposer and props.isSingleRow == true

	local attachmentPreview
	if FFlagBuildChatCompactMessageAttachments then
		attachmentPreview = useAttachmentPreview(
			testId,
			if FFlagBuildChatAttachmentTelemetry then props.previewFrom else nil
		)
	end

	local state
	local setState
	if not FFlagBuildChatCompactMessageAttachments and FFlagBuildChatPasteAsAttachment then
		state, setState = React.useState(nil)
	end

	local localization
	if not FFlagBuildChatCompactMessageAttachments and FFlagBuildChatPasteAsAttachment then
		localization = useLocalization({
			pastedTextTitle = LocalizationStrings.CHAT_PASTED_TEXT_TITLE,
		})
	end

	local state2
	local setState2
	if not FFlagBuildChatCompactMessageAttachments and FFlagBuildChatAttachTextFiles then
		state2, setState2 = React.useState(nil)
	end

	local v = (
		FFlagBuildExperienceInertResourceAttachmentChip
		or FFlagBuildExperienceLibrary and props.onRemove == nil
	)
		and props.onActivateAttachment == nil
	for layoutOrder, attachment in props.attachments do
		local onRemove = if FFlagBuildLibraryAttachPhotosAndFiles and props.isRemovable ~= nil and not props.isRemovable(attachment)
			then nil
			else props.onRemove
		local onActivateAttachment = props.onActivateAttachment

		local v2
		if FFlagBuildLibraryAttachPhotosAndFiles then
			v2 = (FFlagBuildExperienceInertResourceAttachmentChip or FFlagBuildExperienceLibrary and onRemove == nil)
				and onActivateAttachment == nil
		end

		local pastedText =
			if FFlagBuildChatPasteAsAttachment then pastedTextAttachment.getPastedText(attachment) else nil

		local fileName = if FFlagBuildChatAttachTextFiles then pickedTextFileAttachment.getFileName(attachment) else nil

		elements[`Attachment-{layoutOrder}`] = if FFlagBuildChatPasteAsAttachment and pastedText ~= nil
			then React.createElement(PastedTextTile, {
				LayoutOrder = layoutOrder,
				text = pastedText,
				onActivated = if FFlagBuildChatCompactMessageAttachments
					then attachmentPreview.getOpenPreview(attachment)
					else function()
						releaseFocusedTextBox()
						setState(pastedText)
					end,
				onRemove = if onRemove ~= nil
					then function()
						onRemove(layoutOrder)
					end
					else nil,

				testId = `{testId}.Attachment.{layoutOrder}`,
			})
			elseif FFlagBuildChatAttachTextFiles and fileName ~= nil then React.createElement(TextFileTile, {
				LayoutOrder = layoutOrder,
				fileName = fileName,
				status = if FFlagBuildChatAttachmentTelemetry then getResourceAttachmentStatus(attachment)
					elseif attachment.type == "resource" then attachment.loadStatus
					else nil,

				onActivated = if FFlagBuildChatCompactMessageAttachments
					then attachmentPreview.getOpenPreview(attachment)
					else function()
						setState2(attachment)
					end,
				onRemove = if onRemove ~= nil
					then function()
						onRemove(layoutOrder)
					end
					else nil,

				testId = `{testId}.Attachment.{layoutOrder}`,
			})
			elseif FFlagBuildChatResourceAttachmentTiles then React.createElement(ResourceTile, {
				LayoutOrder = layoutOrder,
				attachment = attachment,
				onActivated = if onActivateAttachment ~= nil
					then function()
						onActivateAttachment(layoutOrder)
					end
					else nil,

				onRemove = if onRemove ~= nil
					then function()
						onRemove(layoutOrder)
					end
					else nil,

				testId = `{testId}.Attachment.{layoutOrder}`,
			})
			else React.createElement(Chip, {
				LayoutOrder = layoutOrder,
				onActivated = if (if FFlagBuildLibraryAttachPhotosAndFiles then v2 else v)
					then nil
					else function()
						if onActivateAttachment ~= nil then
							onActivateAttachment(layoutOrder)
						elseif onRemove ~= nil then
							onRemove(layoutOrder)
						end
					end,
				Selectable = if (if FFlagBuildLibraryAttachPhotosAndFiles then v2 else v) then false else nil,

				size = ChipSize.Small,
				text = if attachment.type == "resource_link" then attachment.name else attachment.resource.uri,
				trailing = if onRemove == nil then nil
					elseif (if FFlagBuildLibraryAttachPhotosAndFiles then v2 else v) or onActivateAttachment ~= nil
					then {
						iconName = Foundation.Enums.IconName.X,
						onActivated = function()
							onRemove(layoutOrder)
						end,
					}
					else Foundation.Enums.IconName.X,
				variant = ChipVariant.Standard,
				testId = `{testId}.Attachment.{layoutOrder}`,
			})
	end

	if not FFlagBuildChatCompactMessageAttachments and FFlagBuildChatPasteAsAttachment and state ~= nil then
		elements.PastedTextPreview = React.createElement(ChatTextAttachmentPreviewSheet, {
			text = state,
			title = localization.pastedTextTitle,
			onClose = function()
				setState(nil)
			end,
			testId = `{testId}.PastedTextPreview`,
		})
	else
		elements.PastedTextPreview = nil
	end

	if FFlagBuildChatAttachTextFiles then
		if not FFlagBuildChatCompactMessageAttachments and state2 ~= nil and state2.type == "resource" then
			elements.PickedFilePreview = React.createElement(ChatTextAttachmentPreviewSheet, {
				text = state2.resource.text,
				title = pickedTextFileAttachment.getFileName(state2),
				onClose = function()
					setState2(nil)
				end,
				testId = `{testId}.PickedFilePreview`,
			})
		else
			elements.PickedFilePreview = nil
		end
	end

	elements.AttachmentPreview = if FFlagBuildChatCompactMessageAttachments then attachmentPreview.sheet else nil

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = {
			["row wrap gap-small size-full-0 auto-y"] = not isSingleRow,
			["row align-y-center gap-small auto-xy"] = isSingleRow,
			["align-x-right"] = props.alignRight == true,
		},
		testId = testId,
	}, elements)
end

return React.memo(ChatResourceAttachmentList)