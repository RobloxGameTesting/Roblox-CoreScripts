local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local useChatPlaytestFooter = require(BuildExperience.Chat.useChatPlaytestFooter)
local useChatSessionCore = require(BuildExperience.Chat.useChatSessionCore)
local useDictationTelemetryGranularity = require(BuildExperience.Components.Chat.useDictationTelemetryGranularity)
local FFlagBuildExperienceComposerDictation = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictation)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local FFlagBuildChatAttachPhotos = require(BuildExperience.Flags.FFlagBuildChatAttachPhotos)
local FFlagBuildChatAttachTextFiles = require(BuildExperience.Flags.FFlagBuildChatAttachTextFiles)
local FFlagBuildLibraryAttachPhotosAndFiles = require(BuildExperience.Flags.FFlagBuildLibraryAttachPhotosAndFiles)
local ChatSheetView = require(BuildExperience.Components.ChatSheet.ChatSheetView)
local useChatSheetViewModel = require(BuildExperience.Components.ChatSheet.useChatSheetViewModel)
local GetAssistantBuildStore = require(BuildExperience.Stores.GetAssistantBuildStore)
local GetCreatorAgentResumeStore = require(BuildExperience.Stores.GetCreatorAgentResumeStore)
local GetLibraryStore = require(BuildExperience.Stores.GetLibraryStore)
local getCurrentExperienceProject = require(BuildExperience.utils.getCurrentExperienceProject)
local useLibraryChatComposer = require(script.Parent.useLibraryChatComposer)
local FFlagBuildExperiencePromptQueue = require(BuildExperience.Flags.FFlagBuildExperiencePromptQueue)
local PromptQueueUiTypes = require(BuildExperience.PromptQueue.PromptQueueUiTypes)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local useGamePermissions = require(BuildExperience.useGamePermissions)

local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local useBuildModelSelection = require(BuildExperience.Chat.useBuildModelSelection)
local ModelPickerTypes = require(BuildExperience.Components.ModelPicker.ModelPickerTypes)

local useChatSheetFundingRecovery = require(BuildExperience.Components.ChatSheet.useChatSheetFundingRecovery)

local usePromptQueue =
	if FFlagBuildExperiencePromptQueue then require(BuildExperience.PromptQueue.usePromptQueue) else nil

local function noop() end

local function useLibraryChatSheetViewModel(data)
	local onClose = data.onClose or noop
	local v = data.isOpen == nil or data.isOpen
	local signalState = SignalsReact.useSignalState(GetAssistantBuildStore().getIsDisabled)
	local creatorAgentResumeStore = GetCreatorAgentResumeStore()
	local currentExperienceProject = getCurrentExperienceProject()
	local universeId = data.universeId or currentExperienceProject.universeId
	local chatPermissions
	local isChatReadOnly = false
	local v2 = false
	if FFlagBuildCheckGamePermissions then
		local gamePermissions, v3 = useGamePermissions({ universeId = universeId })
		chatPermissions = gamePermissions
		isChatReadOnly = not gamePermissions.canEditOnBuild
		v2 = v3
	end

	local chatSessionCore = useChatSessionCore({
		universeId = universeId,
		placeId = data.placeId or currentExperienceProject.placeId,
		sessionId = data.sessionId,
		autoFocusComposer = false,
		hydrateHistoryWhen = v,
		sendMessageWhen = not isChatReadOnly,
		isLibraryChat = true,
		onPromptFailure = GetLibraryStore().reportPromptFailure,
		enablesPromptQueue = if FFlagBuildExperiencePromptQueue then true else nil,
	})

	local promptQueue
	if FFlagBuildExperiencePromptQueue then
		local isOpen = GetLibraryStore().useIsOpen()

		promptQueue = usePromptQueue(chatSessionCore, { universeId = universeId, isVisible = v or isOpen })
	end
	local chatPlaytestFooter = useChatPlaytestFooter(chatSessionCore, "ChatSheetPlaytestCta")
	local modelPicker
	if FFlagBuildExperienceModelPicker then
		modelPicker = useBuildModelSelection(
			universeId,
			data.modelSelectionDraftId,
			data.modelPicker,
			chatSessionCore.modelSessionModels,
			chatSessionCore.hasPreparedModelSession,
			chatSessionCore.internalTesting
		)
	end
	local isComposerSendBlocked = useLibraryChatComposer(chatSessionCore, v, isChatReadOnly, modelPicker, promptQueue)

	React.useEffect(function()
		if v and signalState then
			onClose()
		end
	end, { v, signalState, onClose })

	React.useEffect(function()
		if not v then
			creatorAgentResumeStore.setActiveTarget(nil)
			return
		end
		creatorAgentResumeStore.setActiveTarget({
			universeId = universeId,
			sessionId = data.sessionId,
		})
		return function()
			creatorAgentResumeStore.setActiveTarget(nil)
		end
	end, { creatorAgentResumeStore, v, universeId, data.sessionId })

	local composerResourceAttachments = chatSessionCore.composerResourceAttachments
	local removeComposerResourceAttachmentAtIndex = chatSessionCore.removeComposerResourceAttachmentAtIndex
	local onRemoveComposerResourceAttachment = React.useCallback(function(key: number)
		local composerResourceAttachment = composerResourceAttachments[key]
		removeComposerResourceAttachmentAtIndex(key)
		if composerResourceAttachment ~= nil then
			GetLibraryStore().reportChipEvent("Removed", {
				chatTypes.getResourceAttachmentUri(composerResourceAttachment),
			})
		end
	end, { composerResourceAttachments, removeComposerResourceAttachmentAtIndex })
	local onActivateComposerResourceAttachment = React.useCallback(function(key: number)
		local composerResourceAttachment = composerResourceAttachments[key]
		if composerResourceAttachment ~= nil then
			GetLibraryStore().reportChipEvent("Activated", {
				chatTypes.getResourceAttachmentUri(composerResourceAttachment),
			})
		end
	end, { composerResourceAttachments })
	local fn = if promptQueue ~= nil then promptQueue.onSend else chatSessionCore.sendMessage
	local onSend = React.useCallback(function(callback)
		local resourceAttachmentUris = {}
		for _, composerResourceAttachment in composerResourceAttachments do
			table.insert(resourceAttachmentUris, chatTypes.getResourceAttachmentUri(composerResourceAttachment))
		end
		local result = fn(callback)

		local wasLastSendQueued = promptQueue ~= nil
			and promptQueue.wasLastSendQueued ~= nil
			and promptQueue.wasLastSendQueued()
		if result and not wasLastSendQueued and #resourceAttachmentUris > 0 then
			GetLibraryStore().reportChipEvent("Sent", resourceAttachmentUris)
		end
		return result
	end, { composerResourceAttachments, fn, promptQueue })

	local creatorCreditRecovery
	if FFlagBuildExperienceModelPicker then
		creatorCreditRecovery = useChatSheetFundingRecovery(
			chatSessionCore,
			modelPicker,
			universeId,
			data.placeId or currentExperienceProject.placeId,
			data.sessionId,
			v
		)
	end

	local getDictationTelemetryGranularity
	if FFlagBuildExperienceComposerDictation or FFlagBuildChatAttachmentTelemetry then
		getDictationTelemetryGranularity = useDictationTelemetryGranularity(
			universeId,
			data.placeId or currentExperienceProject.placeId,
			chatSessionCore.currentSessionId or data.sessionId
		)
	end

	return {
		dictationSurface = (FFlagBuildExperienceComposerDictation or FFlagBuildChatAttachmentTelemetry)
			and "library_sheet"
			or nil,

		getDictationTelemetryGranularity = getDictationTelemetryGranularity,
		isOpen = v,
		creatorCreditRecovery = creatorCreditRecovery,
		onClose = onClose,
		sheetComponent = Foundation.Sheet,
		snapPoints = data.snapPoints,
		defaultSnapPointIndex = data.defaultSnapPointIndex,
		messages = chatSessionCore.messages,
		localToolActions = chatSessionCore.localToolActions,
		answerForm = chatSessionCore.answerForm,
		onSubmitAnswerText = chatSessionCore.submitAnswerText,
		clockBinding = chatSessionCore.clockBinding,
		onPlaytest = chatPlaytestFooter.onPlaytest,
		isPlaytestLoading = chatPlaytestFooter.isPlaytestLoading,
		isHistoryLoading = chatSessionCore.isHistoryLoading or v2,
		scrollingFrameRef = chatSessionCore.setScrollingFrame,
		anchorScrollToInstance = chatSessionCore.anchorScrollToInstance,
		modelPicker = modelPicker,
		composerText = chatSessionCore.composerText,
		composerErrorText = chatSessionCore.composerErrorText,
		onComposerChanged = chatSessionCore.setComposerText,
		composerImages = chatSessionCore.composerImages,
		onComposerImagesChanged = chatSessionCore.setComposerImages,
		onRetryComposerImage = chatSessionCore.retryComposerImage,
		composerResourceAttachments = chatSessionCore.composerResourceAttachments,
		onAddComposerPickedTextFiles = if FFlagBuildLibraryAttachPhotosAndFiles and FFlagBuildChatAttachTextFiles
			then chatSessionCore.addComposerPickedTextFiles
			else nil,

		onAddComposerPickedImages = if FFlagBuildLibraryAttachPhotosAndFiles and FFlagBuildChatAttachPhotos
			then chatSessionCore.addComposerPickedImages
			else nil,

		onRemoveComposerResourceAttachment = onRemoveComposerResourceAttachment,
		onActivateComposerResourceAttachment = onActivateComposerResourceAttachment,
		isComposerSendBlocked = isComposerSendBlocked,
		tracksExternalComposerText = true,
		textBoxRef = chatSessionCore.textBoxRef,
		isAssistantResponding = chatSessionCore.isAssistantResponding,
		canStopAssistantResponse = chatSessionCore.canStopAssistantResponse,
		canSendWhileResponding = chatSessionCore.canSendWhileResponding,
		promptQueue = promptQueue,
		allowsComposerTypingWhileResponding = true,
		isChatReadOnly = isChatReadOnly,
		chatPermissions = chatPermissions,
		reservesHandleSpace = true,
		onSend = onSend,
		onStop = chatSessionCore.stopAssistantResponse,
		onOpenChat = noop,
	}
end

return useLibraryChatSheetViewModel