local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local AttachmentIcon = require(script.Parent.ChatAttachmentTile.AttachmentIcon)
local ChatAttachmentOverflowMenu = require(script.Parent.ChatAttachmentOverflowMenu)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildChatAttachmentOverflowMenu = require(BuildExperience.Flags.FFlagBuildChatAttachmentOverflowMenu)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local FFlagBuildChatAttachmentOverflowPreview = require(BuildExperience.Flags.FFlagBuildChatAttachmentOverflowPreview)
local FFlagBuildChatPreviewImages = require(BuildExperience.Flags.FFlagBuildChatPreviewImages)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local pastedTextAttachment = require(BuildExperience.Chat.pastedTextAttachment)
local pickedTextFileAttachment = require(BuildExperience.Chat.pickedTextFileAttachment)
local collapseWhitespace = require(script.Parent.ChatAttachmentTile.collapseWhitespace)
local getChatImageContent = require(BuildExperience.Chat.getChatImageContent)
local useAttachmentPreview = require(script.Parent.useAttachmentPreview)

local Chip = Foundation.Chip
local Icon = Foundation.Icon
local Image = Foundation.Image
local View = Foundation.View

local ChipSize = Foundation.Enums.ChipSize
local ChipVariant = Foundation.Enums.ChipVariant
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local function ignoreItemPress() end

local function getHiddenImageNameStrings(limit: number)
	local hiddenImageNameStrings = {}
	for i = 4, limit do
		hiddenImageNameStrings[`Image-{i}`] = { LocalizationStrings.CHAT_ATTACHMENT_IMAGE_NUMBER, number = i }
	end
	return hiddenImageNameStrings
end

local function getItemText(resourceAttachment) -- 1 equivalent call inferred from this helper
	local pastedText = pastedTextAttachment.getPastedText(resourceAttachment)
	if pastedText ~= nil then
		return (collapseWhitespace(pastedText))
	elseif resourceAttachment.type == "resource_link" then
		return resourceAttachment.name
	end
	return pickedTextFileAttachment.getFileName(resourceAttachment) or resourceAttachment.resource.uri
end

local function Tile(props)
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "size-800-800 radius-medium bg-shift-200",
		testId = props.testId,
	}, {
		Content = React.createElement(React.Fragment, nil, props.children),

		Press = if props.onActivated ~= nil
			then React.createElement(View, {
				onActivated = props.onActivated,
				tag = "size-full radius-medium",
				ZIndex = 2,
				testId = `{props.testId}.Press`,
			})
			else nil,
	})
end

local function ChatMessageAttachmentList(props)
	local testId = props.testId or "ChatMessageAttachmentList"
	local tokens = useTokens()
	local attachmentPreview = useAttachmentPreview(testId, FFlagBuildChatAttachmentTelemetry and "History" or nil)

	local localization
	if FFlagBuildChatAttachmentOverflowMenu then
		localization = useLocalization(getHiddenImageNameStrings(#props.images))
	end

	local children = {}

	for i = 1, math.min(#props.images, 3) do
		local image = props.images[i]
		local testId2 = `{testId}.Image.{i}`
		children[`Image-{i}`] = React.createElement(Tile, {
			LayoutOrder = i,
			onActivated = if FFlagBuildChatPreviewImages then attachmentPreview.getOpenImagePreview(image) else nil,
			testId = testId2,
		}, {
			Image = React.createElement(Image, {
				ImageContent = getChatImageContent(image),
				ScaleType = Enum.ScaleType.Crop,
				tag = "size-full radius-medium",
				testId = `{testId2}.Image`,
			}),
		})
	end

	for i = 1, math.min(#props.resourceAttachments, 3 - #props.images) do
		local resourceAttachment = props.resourceAttachments[i]
		local testId2 = `{testId}.Attachment.{i}`
		children[`Attachment-{i}`] = React.createElement(Tile, {
			LayoutOrder = #props.images + i,
			onActivated = attachmentPreview.getOpenPreview(resourceAttachment),
			testId = testId2,
		}, {
			Center = React.createElement(View, {
				tag = "row align-x-center align-y-center size-full",
			}, {
				Icon = React.createElement(Icon, {
					name = AttachmentIcon.fromResourceAttachment(resourceAttachment),
					size = IconSize.Small,
					style = tokens.Color.Content.Emphasis,
					testId = `{testId2}.Icon`,
				}),
			}),
		})
	end

	local v = #props.images + #props.resourceAttachments - 3
	if FFlagBuildChatAttachmentOverflowMenu and v > 0 then
		local items = {}
		for i = 4, #props.images do
			table.insert(items, {
				id = `Image-{i}`,
				text = localization[`Image-{i}`],
				icon = IconName.Image,
				onActivated = FFlagBuildChatPreviewImages and attachmentPreview.getOpenImagePreview(props.images[i])
					or ignoreItemPress,
			})
		end

		for i = math.max(3 - #props.images, 0) + 1, #props.resourceAttachments do
			local resourceAttachment = props.resourceAttachments[i]
			table.insert(items, {
				id = `Attachment-{i}`,
				text = getItemText(resourceAttachment), -- inferred equivalent call
				icon = AttachmentIcon.fromResourceAttachment(resourceAttachment),
				onActivated = FFlagBuildChatAttachmentOverflowPreview
					and attachmentPreview.getOpenPreview(resourceAttachment)
					or ignoreItemPress,
			})
		end

		children.Overflow = React.createElement(ChatAttachmentOverflowMenu, {
			items = items,
			text = `+{math.min(v, 999)}`,
			LayoutOrder = 4,
			testId = `{testId}.Overflow`,
		})
	elseif v > 0 then
		children.Overflow = React.createElement(Chip, {
			LayoutOrder = 4,
			onActivated = nil,
			Selectable = false,
			size = ChipSize.Medium,
			text = `+{math.min(v, 999)}`,
			variant = ChipVariant.Standard,
			testId = `{testId}.Overflow`,
		})
	end

	children.AttachmentPreview = attachmentPreview.sheet

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row wrap align-x-right align-y-center gap-xsmall size-full-0 auto-y",
		testId = testId,
	}, children)
end

return React.memo(ChatMessageAttachmentList)