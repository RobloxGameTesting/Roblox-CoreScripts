local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local ModelPickerTypes = require(BuildExperience.Components.ModelPicker.ModelPickerTypes)
local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local FFlagBuildExperiencePromptQueue = require(BuildExperience.Flags.FFlagBuildExperiencePromptQueue)
local FFlagBuildExperienceSingleLineComposer = require(BuildExperience.Flags.FFlagBuildExperienceSingleLineComposer)
local FFlagBuildEnableFTUXChips = require(BuildExperience.Flags.FFlagBuildEnableFTUXChips)
local FFlagBuildExperienceInGameShellComposer = require(parent.SharedFlags).FFlagBuildExperienceInGameShellComposer
local FFlagBuildExperienceFTUXChipSendGuidance = require(BuildExperience.Flags.FFlagBuildExperienceFTUXChipSendGuidance)

local FFlagBuildExperienceFTUXChipExhaustedTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceFTUXChipExhaustedTelemetry)
local FFlagBuildFTUXChipInfiniteScroll = require(BuildExperience.Flags.FFlagBuildFTUXChipInfiniteScroll)
local FFlagBuildChatPasteAsAttachment = require(BuildExperience.Flags.FFlagBuildChatPasteAsAttachment)
local FFlagBuildChatAttachmentMenu = require(BuildExperience.Flags.FFlagBuildChatAttachmentMenu)
local FFlagBuildExperienceComposerDictation = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictation)

local FFlagBuildExperienceComposerDictationChips = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictationChips)
local FFlagBuildChatAttachTextFiles = require(BuildExperience.Flags.FFlagBuildChatAttachTextFiles)
local FFlagBuildChatAttachPhotos = require(BuildExperience.Flags.FFlagBuildChatAttachPhotos)
local FFlagBuildChatAttachmentsInComposer = require(BuildExperience.Flags.FFlagBuildChatAttachmentsInComposer)
local FFlagBuildChatFilePickerErrorMessages = require(BuildExperience.Flags.FFlagBuildChatFilePickerErrorMessages)
local FFlagBuildChatSingularTruncatedMessages = require(BuildExperience.Flags.FFlagBuildChatSingularTruncatedMessages)
local FFlagBuildChatCapturesMaxImagesMessage = require(BuildExperience.Flags.FFlagBuildChatCapturesMaxImagesMessage)
local FFlagBuildLibraryAttachPhotosAndFiles = require(BuildExperience.Flags.FFlagBuildLibraryAttachPhotosAndFiles)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)

local ChatSessionTelemetryGranularityContext = if FFlagBuildChatAttachmentTelemetry
	then require(BuildExperience.Chat.ChatSessionTelemetryGranularityContext)
	else nil

local FIntBuildChatMaxResourceAttachments = require(BuildExperience.Flags.FIntBuildChatMaxResourceAttachments)

local FIntBuildChatMaxFilesSnackbarAutoDismissSeconds = require(BuildExperience.Flags.FIntBuildChatMaxFilesSnackbarAutoDismissSeconds)
local isImageAttachmentSupported = require(BuildExperience.utils.isImageAttachmentSupported)

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local createGalleryCaptureSource = require(parent.Moments.createGalleryCaptureSource)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local chatConstants = require(BuildExperience.Chat.chatConstants)
local getRemainingImageAttachments = require(BuildExperience.Chat.getRemainingImageAttachments)
local pastedTextAttachment = require(BuildExperience.Chat.pastedTextAttachment)
local getRemainingResourceAttachments = require(BuildExperience.Chat.getRemainingResourceAttachments)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local ChatCaptureGalleryContainer = require(script.Parent.ChatCaptureGallery.ChatCaptureGalleryContainer)
local ChatComposer = require(script.Parent.ChatComposer)
local ChatComposerAttachmentRow = require(script.Parent.ChatComposerAttachmentRow)
local createComposerAttachmentTelemetry = require(script.Parent.createComposerAttachmentTelemetry)
local ChatImagePreviewList = require(script.Parent.ChatImagePreviewList)
local createComposerDictationTelemetry = require(script.Parent.createComposerDictationTelemetry)
local matchPromptChip = require(script.Parent.matchPromptChip)
local PromptChipGroup = require(script.Parent.PromptChipGroup)
local ChatResourceAttachmentList = require(script.Parent.ChatResourceAttachmentList)
local PromptQueuePanel = require(script.Parent.PromptQueuePanel)
local PromptQueueUiTypes = require(BuildExperience.PromptQueue.PromptQueueUiTypes)
local useMaxAttachmentsMessage = require(script.Parent.useMaxAttachmentsMessage)
local usePickFiles = require(script.Parent.usePickFiles)
local usePickedImages = require(script.Parent.usePickedImages)
local usePickedTextFiles = require(script.Parent.usePickedTextFiles)
local AutoDismissSnackbar = require(BuildExperience.Components.AutoDismissSnackbar.AutoDismissSnackbar)

local View = Foundation.View
local Text = Foundation.Text
local IconName = Foundation.Enums.IconName

local function renderMaxAttachmentsSnackbar(count: number, title: string, onClose, testId: string)
	return React.createElement(React.Fragment, nil, {
		[`Shown{count}`] = React.createElement(AutoDismissSnackbar, {
			title = title,
			onClose = onClose,
			autoDismissSeconds = FIntBuildChatMaxFilesSnackbarAutoDismissSeconds,
			testId = testId,
		}),
	})
end

local function createChipTranscriptHandler(promptChips, onPromptChipActivated) -- 1 equivalent call inferred from this helper
	return function(p: string): boolean
		local result = matchPromptChip(p, promptChips)
		if result == nil then
			return false
		end
		onPromptChipActivated(result)
		return true
	end
end

local function getTruncatedAddedCount(p, attachments: number) -- 4 equivalent calls inferred from this helper
	local pickError = p.pickError
	return if pickError ~= nil and pickError.addedCount ~= nil then pickError.addedCount else attachments
end

local function createPickErrorSnackbar(p, pickFailed: string, truncated: string, testId: string) -- 2 equivalent calls inferred from this helper
	local pickError = p.pickError
	if pickError == nil then
		return nil
	end
	return renderMaxAttachmentsSnackbar(
		pickError.count,
		if pickError.reason == "Truncated" then truncated else pickFailed,
		p.dismissPickError,
		testId
	)
end

local function withSurface(callback, dictationSurface) -- 2 equivalent calls inferred from this helper
	if callback ~= nil then
		return function(p)
			callback(p, dictationSurface)
		end
	end
	return nil
end

local function logsRemoval(onRemoveResourceAttachment, resourceAttachments, p) -- 1 equivalent call inferred from this helper
	if onRemoveResourceAttachment ~= nil then
		return function(key: number)
			local resourceAttachment = resourceAttachments[key]
			if resourceAttachment ~= nil then
				p.logResourceRemoved(resourceAttachment)
			end
			onRemoveResourceAttachment(key)
		end
	end
	return nil
end

local function countNewCaptures(items, images)
	local captureSet = {}
	for _, image in images do
		if image.capture ~= nil then
			captureSet[image.capture] = true
		end
	end
	local count = 0
	for _, item in items do
		if not captureSet[item] then
			count += 1
		end
	end
	return count
end

local function countScreenshots(captures) -- 1 equivalent call inferred from this helper
	local count = 0
	for _, capture in captures do
		if capture.CaptureType == Enum.CaptureType.Screenshot then
			count += 1
		end
	end
	return count
end

local function useDictationOptions(props, promptChips, flag: boolean)
	if not FFlagBuildExperienceComposerDictation then
		return nil
	end
	local onPromptChipActivated = props.onPromptChipActivated

	local v = FFlagBuildExperienceComposerDictationChips and flag and #promptChips > 0 and onPromptChipActivated ~= nil
	local dictationSurface = props.dictationSurface
	local getDictationTelemetryGranularity = props.getDictationTelemetryGranularity
	local isDictationSurfaceVisible = props.isDictationSurfaceVisible
	return React.useMemo(
		function()
			return {
				surface = dictationSurface or "other",
				getTelemetryGranularity = getDictationTelemetryGranularity,
				isSurfaceVisible = isDictationSurfaceVisible,
				onTranscript = if v and onPromptChipActivated ~= nil
					then createChipTranscriptHandler(promptChips, onPromptChipActivated) -- inferred equivalent call
					else nil,
			}
		end,
		{
			dictationSurface,
			getDictationTelemetryGranularity,
			isDictationSurfaceVisible,
			v,
			if v then onPromptChipActivated else nil,
			if v then promptChips else nil,
		}
	)
end

local function ChatActions(props)
	local images = props.images or {}
	local resourceAttachments = props.resourceAttachments or {}
	local promptChips = props.promptChips or {}

	local dictationSurface = if FFlagBuildChatAttachmentTelemetry then props.dictationSurface or "other" else nil

	local v = if FFlagBuildChatAttachmentTelemetry
		then React.useMemo(function()
			return createComposerAttachmentTelemetry({
				surface = dictationSurface,
				getGranularity = props.getDictationTelemetryGranularity,
			})
		end, { dictationSurface, props.getDictationTelemetryGranularity })
		else nil

	local maxAttachmentsMessage
	if FFlagBuildChatCapturesMaxImagesMessage then
		maxAttachmentsMessage = useMaxAttachmentsMessage(getRemainingResourceAttachments(resourceAttachments) > 0)
	end

	local pickedTextFiles = if FFlagBuildChatAttachTextFiles
		then usePickedTextFiles({
			resourceAttachments = resourceAttachments,
			onAddPickedTextFiles = if FFlagBuildChatAttachmentTelemetry
				then withSurface(props.onAddPickedTextFiles, dictationSurface) -- inferred equivalent call
				else props.onAddPickedTextFiles,
			onPickAtLimit = if FFlagBuildChatCapturesMaxImagesMessage then maxAttachmentsMessage.show else nil,
			onPickFinished = if FFlagBuildChatAttachmentTelemetry
				then function(p)
					v.logFilePickFinished("files", p)
				end
				else nil,
		})
		else nil

	local v2 = if FFlagBuildChatCapturesMaxImagesMessage then getRemainingImageAttachments(images) > 0 else nil

	local maxAttachmentsMessage2 = if FFlagBuildChatCapturesMaxImagesMessage then useMaxAttachmentsMessage(v2) else nil

	local pickedImages = if FFlagBuildChatAttachPhotos
		then usePickedImages({
			images = images,
			onAddPickedImages = if FFlagBuildChatAttachmentTelemetry
				then withSurface(props.onAddPickedImages, dictationSurface) -- inferred equivalent call
				else props.onAddPickedImages,
			onPickAtLimit = if FFlagBuildChatCapturesMaxImagesMessage then maxAttachmentsMessage2.show else nil,
			onPickFinished = if FFlagBuildChatAttachmentTelemetry
				then function(p)
					v.logFilePickFinished("photos", p)
				end
				else nil,
		})
		else nil

	local flag = #images > 0
	local flag2 = #resourceAttachments > 0
	local v3 = FFlagBuildEnableFTUXChips and (#promptChips > 0 or props.isPromptChipsLoading == true)

	local hasFtuxGuidanceText = FFlagBuildExperienceFTUXChipSendGuidance and v3 and props.ftuxGuidanceText ~= nil
	local layoutOrder = if flag2 then (if flag then 3 else 2) elseif flag then 2 else 1
	local dictation = useDictationOptions(props, promptChips, v3)
	local state, setState = React.useState("unmounted")
	local ref = React.useRef(nil)

	local ref2 = if FFlagBuildChatAttachmentTelemetry then React.useRef(nil) else nil

	local ref3 = React.useRef(false)
	local imageAttachmentSupported = props.allowImageAttachments ~= false and isImageAttachmentSupported()

	local localization
	if FFlagBuildChatAttachmentMenu then
		localization = useLocalization({
			captures = LocalizationStrings.CHAT_ATTACHMENT_MENU_CAPTURES,
			files = if FFlagBuildChatAttachTextFiles then LocalizationStrings.CHAT_ATTACHMENT_MENU_FILES else nil,
			maxFiles = if FFlagBuildChatAttachTextFiles
				then { LocalizationStrings.CHAT_ATTACHMENT_MAX_FILES, limit = FIntBuildChatMaxResourceAttachments }
				else nil,

			photos = if FFlagBuildChatAttachPhotos then LocalizationStrings.CHAT_ATTACHMENT_MENU_PHOTOS else nil,
			maxImages = if FFlagBuildChatAttachPhotos or FFlagBuildChatCapturesMaxImagesMessage
				then { LocalizationStrings.CHAT_ATTACHMENT_MAX_IMAGES, limit = chatConstants.MAX_IMAGE_ATTACHMENTS }
				else nil,

			pickFailed = if FFlagBuildChatFilePickerErrorMessages and (FFlagBuildChatAttachTextFiles or FFlagBuildChatAttachPhotos)
				then LocalizationStrings.CHAT_ATTACHMENT_PICK_FAILED
				else nil,

			filesTruncated = if FFlagBuildChatFilePickerErrorMessages and FFlagBuildChatAttachTextFiles
				then (if FFlagBuildChatSingularTruncatedMessages and getTruncatedAddedCount( -- inferred equivalent call
					pickedTextFiles,
					FIntBuildChatMaxResourceAttachments
				) == 1 then LocalizationStrings.CHAT_ATTACHMENT_FILES_TRUNCATED_SINGULAR else {
					LocalizationStrings.CHAT_ATTACHMENT_FILES_TRUNCATED,
					count = getTruncatedAddedCount(pickedTextFiles, FIntBuildChatMaxResourceAttachments), -- inferred equivalent call
				})
				else nil,

			imagesTruncated = if FFlagBuildChatFilePickerErrorMessages and FFlagBuildChatAttachPhotos
				then (if FFlagBuildChatSingularTruncatedMessages and getTruncatedAddedCount( -- inferred equivalent call
					pickedImages,
					chatConstants.MAX_IMAGE_ATTACHMENTS
				) == 1 then LocalizationStrings.CHAT_ATTACHMENT_IMAGES_TRUNCATED_SINGULAR else {
					LocalizationStrings.CHAT_ATTACHMENT_IMAGES_TRUNCATED,
					count = getTruncatedAddedCount(pickedImages, chatConstants.MAX_IMAGE_ATTACHMENTS), -- inferred equivalent call
				})
				else nil,
		})
	end

	local function setCapturedImages(captures)
		if props.onImagesChanged == nil then
			return
		end
		local list = {}

		if FFlagBuildChatAttachPhotos then
			local captureSet = {}
			for _, capture in captures do
				captureSet[capture] = true
			end
			local captureSet2 = {}
			for _, image in images do
				if image.capture == nil or captureSet[image.capture] then
					table.insert(list, image)
				end
				if image.capture ~= nil then
					captureSet2[image.capture] = true
				end
			end
			for _, capture in captures do
				if not captureSet2[capture] then
					table.insert(list, { capture = capture })
				end
			end
		else
			for _, capture in captures do
				local foundImage
				for _, image in images do
					if image.capture == capture then
						foundImage = image
						break
					end
				end
				table.insert(list, foundImage or { capture = capture })
			end
		end
		if FFlagBuildChatAttachmentTelemetry then
			props.onImagesChanged(list, dictationSurface)
		else
			props.onImagesChanged(list)
		end
	end

	local function openCaptureGallery()
		ref3.current = true
		if FFlagBuildChatAttachmentTelemetry then
			local current = v.startCaptureGalleryPickTelemetry()
			ref2.current = current
			ref.current = createGalleryCaptureSource(nil, current.onInitialLoad, { Enum.CaptureType.Screenshot })
		else
			ref.current = createGalleryCaptureSource(nil, nil, { Enum.CaptureType.Screenshot })
		end
		setState("open")
	end

	local fn = if FFlagBuildChatCapturesMaxImagesMessage
		then function()
			if v2 then
				openCaptureGallery()
			else
				if FFlagBuildChatAttachmentTelemetry then
					v.logCapturePickAtLimit()
				end
				maxAttachmentsMessage2.show()
			end
		end
		else nil

	local function requestCloseCaptureGallery() -- 1 equivalent call inferred from this helper
		setState("closing")
	end

	local function confirmCaptureGallery(items)
		if FFlagBuildChatAttachmentTelemetry and ref2.current ~= nil then
			ref2.current.confirm(countNewCaptures(items, images))
		end
		setCapturedImages(items)
		requestCloseCaptureGallery() -- inferred equivalent call
	end

	local function handleCaptureGalleryClosed()
		if FFlagBuildChatAttachmentTelemetry and ref2.current ~= nil then
			local current = ref.current
			ref2.current.finish(
				if current ~= nil then countScreenshots(current.getCaptures(false)) else 0 -- inferred equivalent call
			)
			ref2.current = nil
		end
		setState("unmounted")
	end

	local function removeImage(index: number)
		if props.onImagesChanged == nil then
			return
		end
		if FFlagBuildChatAttachmentTelemetry and images[index] ~= nil then
			v.logImageRemoved(images[index])
		end
		local clone = table.clone(images)
		table.remove(clone, index)
		props.onImagesChanged(clone)
	end

	local v4 = if FFlagBuildChatAttachmentTelemetry
		then React.useMemo(function()
			local onAddPastedText = props.onAddPastedText
			if onAddPastedText ~= nil then
				return function(p: string)
					return onAddPastedText(p, dictationSurface)
				end
			end
			return nil
		end, { props.onAddPastedText, dictationSurface })
		else nil

	local initialCaptures = {}
	for _, image in images do
		if image.capture ~= nil then
			table.insert(initialCaptures, image.capture)
		end
	end

	local attachmentMenuItems = if FFlagBuildChatAttachmentMenu then {} else nil

	if FFlagBuildChatAttachPhotos and pickedImages.pick ~= nil then
		table.insert(attachmentMenuItems, {
			id = "photos",
			text = localization.photos,
			icon = IconName.Image,
			onActivated = pickedImages.pick,
		})
	end
	if FFlagBuildChatAttachTextFiles and pickedTextFiles.pick ~= nil then
		table.insert(attachmentMenuItems, {
			id = "files",
			text = localization.files,
			icon = IconName.Page,
			onActivated = pickedTextFiles.pick,
		})
	end
	if FFlagBuildChatAttachmentMenu and imageAttachmentSupported then
		table.insert(attachmentMenuItems, {
			id = "captures",
			text = localization.captures,
			icon = IconName.FrameCamera,
			onActivated = if FFlagBuildChatCapturesMaxImagesMessage then fn else openCaptureGallery,
		})
	end

	local resourceList
	if flag2 then
		resourceList = React.createElement(ChatResourceAttachmentList, {
			LayoutOrder = 1,
			attachments = resourceAttachments,
			onRemove = if FFlagBuildChatAttachmentTelemetry
				then logsRemoval(props.onRemoveResourceAttachment, resourceAttachments, v) -- inferred equivalent call
				else props.onRemoveResourceAttachment,
			isRemovable = if FFlagBuildLibraryAttachPhotosAndFiles then props.isResourceAttachmentRemovable else nil,
			onActivateAttachment = props.onActivateResourceAttachment,
			isSingleRow = if FFlagBuildChatAttachmentsInComposer then true else nil,
			previewFrom = FFlagBuildChatAttachmentTelemetry and "Composer" or nil,
			testId = "ChatActions.ResourceAttachments",
		})
	end

	local children = React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col gap-small size-full-0 auto-y",
	}, {
		PromptQueue = if FFlagBuildExperiencePromptQueue and props.promptQueue ~= nil
			then React.createElement(PromptQueuePanel, {
				LayoutOrder = 0,
				promptQueue = props.promptQueue,
			})
			else nil,

		MaxFilesSnackbar = if FFlagBuildChatCapturesMaxImagesMessage
			then (if FFlagBuildChatAttachTextFiles and maxAttachmentsMessage.count ~= nil then renderMaxAttachmentsSnackbar(
				maxAttachmentsMessage.count,
				localization.maxFiles,
				maxAttachmentsMessage.dismiss,
				"ChatActions.MaxFilesSnackbar"
			) else nil)
			elseif FFlagBuildChatAttachTextFiles and pickedTextFiles.maxMessageCount ~= nil
			then (if FFlagBuildChatAttachPhotos then renderMaxAttachmentsSnackbar(
				pickedTextFiles.maxMessageCount,
				localization.maxFiles,
				pickedTextFiles.dismissMaxMessage,
				"ChatActions.MaxFilesSnackbar"
			) else React.createElement(React.Fragment, nil, {
				[`Shown{pickedTextFiles.maxMessageCount}`] = React.createElement(AutoDismissSnackbar, {
					title = localization.maxFiles,
					onClose = pickedTextFiles.dismissMaxMessage,
					autoDismissSeconds = FIntBuildChatMaxFilesSnackbarAutoDismissSeconds,
					testId = "ChatActions.MaxFilesSnackbar",
				}),
			}))
			else nil,

		MaxImagesSnackbar = if FFlagBuildChatCapturesMaxImagesMessage
			then (if maxAttachmentsMessage2.count ~= nil then renderMaxAttachmentsSnackbar(
				maxAttachmentsMessage2.count,
				localization.maxImages,
				maxAttachmentsMessage2.dismiss,
				"ChatActions.MaxImagesSnackbar"
			) else nil)
			elseif FFlagBuildChatAttachPhotos and pickedImages.maxMessageCount ~= nil then renderMaxAttachmentsSnackbar(
				pickedImages.maxMessageCount,
				localization.maxImages,
				pickedImages.dismissMaxMessage,
				"ChatActions.MaxImagesSnackbar"
			)
			else nil,

		FilesPickErrorSnackbar = if FFlagBuildChatFilePickerErrorMessages and FFlagBuildChatAttachTextFiles
			then createPickErrorSnackbar( -- inferred equivalent call
				pickedTextFiles,
				localization.pickFailed,
				localization.filesTruncated,
				"ChatActions.FilesPickErrorSnackbar"
			)
			else nil,

		ImagesPickErrorSnackbar = if FFlagBuildChatFilePickerErrorMessages and FFlagBuildChatAttachPhotos
			then createPickErrorSnackbar( -- inferred equivalent call
				pickedImages,
				localization.pickFailed,
				localization.imagesTruncated,
				"ChatActions.ImagesPickErrorSnackbar"
			)
			else nil,

		ResourceAttachments = if FFlagBuildChatAttachmentsInComposer then nil else resourceList,
		Images = if not FFlagBuildChatAttachmentsInComposer and flag
			then React.createElement(ChatImagePreviewList, {
				LayoutOrder = if flag2 then 2 else 1,
				images = images,
				onRemove = removeImage,
				onRetry = props.onRetryImage,
				testId = "ChatActions.Images",
			})
			else nil,

		Composer = React.createElement(ChatComposer, {
			dictation = dictation,
			LayoutOrder = layoutOrder,
			modelPicker = if FFlagBuildExperienceModelPicker then props.modelPicker else nil,
			text = props.composerText,
			composerErrorText = props.composerErrorText,
			onChanged = props.onComposerChanged,
			placeholder = props.placeholder,
			textBoxRef = props.textBoxRef,
			isAssistantResponding = props.isAssistantResponding,
			canStopAssistantResponse = props.canStopAssistantResponse,
			canSendWhileResponding = props.canSendWhileResponding,
			allowsTypingWhileResponding = props.allowsTypingWhileResponding,
			images = images,
			isSendBlocked = props.isSendBlocked,
			isFtuxSendGated = if FFlagBuildExperienceFTUXChipSendGuidance then props.isFtuxSendGated else nil,
			isReadOnly = props.isReadOnly,
			tracksExternalText = props.tracksExternalText,
			isAttachmentSupported = if FFlagBuildChatAttachmentMenu then nil else imageAttachmentSupported,
			onOpenCaptureGallery = if FFlagBuildChatAttachmentMenu then nil
				elseif imageAttachmentSupported then openCaptureGallery
				else nil,

			attachmentMenuItems = attachmentMenuItems,
			attachmentTelemetry = if FFlagBuildChatAttachmentTelemetry then v else nil,
			attachmentRow = if FFlagBuildChatAttachmentsInComposer and (flag2 or flag)
				then React.createElement(ChatComposerAttachmentRow, {
					resourceList = resourceList,
					images = images,
					onRemoveImage = removeImage,
					onRetryImage = props.onRetryImage,
					testId = "ChatActions.Attachments",
				})
				else nil,

			onTextPasted = if FFlagBuildChatPasteAsAttachment and (not props.isAssistantResponding or FFlagBuildExperiencePromptQueue and props.promptQueue ~= nil and props.promptQueue.queuesWhileResponding)
				then (if FFlagBuildChatAttachmentTelemetry then v4 else props.onAddPastedText)
				else nil,

			hasSendableAttachments = if FFlagBuildChatPasteAsAttachment
				then (if FFlagBuildChatAttachTextFiles then chatTypes.hasEmbeddedResourceAttachment(resourceAttachments) else pastedTextAttachment.hasPastedText(resourceAttachments))
				else nil,

			onSelectionActivated = if FFlagBuildExperienceInGameShellComposer then props.onSelectionActivated else nil,
			onCaptureActivated = if FFlagBuildExperienceInGameShellComposer then props.onCaptureActivated else nil,
			onSend = props.onSend,
			onStop = props.onStop,
			queuesWhileResponding = if FFlagBuildExperiencePromptQueue and props.promptQueue ~= nil
				then props.promptQueue.queuesWhileResponding
				else nil,

			maxLines = props.maxLines,
			isSingleLine = if FFlagBuildExperienceSingleLineComposer then props.isSingleLine else nil,
			composerDebug = props.composerDebug,
		}),
		PromptChips = if v3
			then React.createElement(PromptChipGroup, {
				LayoutOrder = layoutOrder + (hasFtuxGuidanceText and 2 or 1),
				promptChips = promptChips,
				isLoading = props.isPromptChipsLoading,
				onActivated = props.onPromptChipActivated,
				onExhausted = if FFlagBuildExperienceFTUXChipExhaustedTelemetry or FFlagBuildFTUXChipInfiniteScroll
					then props.onPromptChipExhausted
					else nil,
			})
			else nil,

		FtuxGuidance = if hasFtuxGuidanceText
			then React.createElement(Text, {
				LayoutOrder = layoutOrder + 1,
				Text = props.ftuxGuidanceText,
				tag = "size-full-0 auto-y text-caption-medium text-align-x-left content-muted",
			})
			else nil,

		Gallery = if state ~= "unmounted" and ref ~= nil and ref.current ~= nil
			then React.createElement(ChatCaptureGalleryContainer, {
				captureSource = ref.current,
				initialCaptures = initialCaptures,
				isOpen = state == "open",

				maxSelections =
					if FFlagBuildChatAttachPhotos then getRemainingImageAttachments(images) + #initialCaptures else 2,

				onClose = handleCaptureGalleryClosed,
				onConfirm = confirmCaptureGallery,
				shouldProgressivelyLoad = ref3.current,
			})
			else nil,
	})

	if FFlagBuildChatAttachmentTelemetry and props.getDictationTelemetryGranularity ~= nil then
		return (React.createElement(
			ChatSessionTelemetryGranularityContext.Provider,
			{ value = props.getDictationTelemetryGranularity },
			children
		))
	end
	return children
end

return ChatActions