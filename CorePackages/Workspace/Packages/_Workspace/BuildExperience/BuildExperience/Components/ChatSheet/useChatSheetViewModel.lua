local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local ModelPickerTypes = require(BuildExperience.Components.ModelPicker.ModelPickerTypes)
local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local FFlagBuildChatPasteAsAttachment = require(BuildExperience.Flags.FFlagBuildChatPasteAsAttachment)
local FFlagBuildChatAttachTextFiles = require(BuildExperience.Flags.FFlagBuildChatAttachTextFiles)
local FFlagBuildChatAttachPhotos = require(BuildExperience.Flags.FFlagBuildChatAttachPhotos)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local useBuildModelSelection = require(BuildExperience.Chat.useBuildModelSelection)

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local getRemainingImageAttachments = require(BuildExperience.Chat.getRemainingImageAttachments)
local useChatPlaytestFooter = require(BuildExperience.Chat.useChatPlaytestFooter)
local useBuildPromptDraft = require(BuildExperience.Chat.useBuildPromptDraft)
local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)

local FFlagBuildExperienceDeveloperProductContext = require(BuildExperience.Flags.FFlagBuildExperienceDeveloperProductContext)
local useChatSessionCore = require(BuildExperience.Chat.useChatSessionCore)
local useDictationTelemetryGranularity = require(BuildExperience.Components.Chat.useDictationTelemetryGranularity)
local createComposerDictationTelemetry = require(BuildExperience.Components.Chat.createComposerDictationTelemetry)
local FFlagBuildExperienceComposerDictation = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictation)
local Responsive = require(parent.Responsive)
local BuildPillMenuPortal = require(BuildExperience.Components.BuildPillMenu.BuildPillMenuPortal)
local GetAssistantBuildStore = require(BuildExperience.Stores.GetAssistantBuildStore)
local GetCreatorAgentResumeStore = require(BuildExperience.Stores.GetCreatorAgentResumeStore)
local GetPlayButtonStore = require(BuildExperience.Stores.GetPlayButtonStore)
local getCurrentExperienceProject = require(BuildExperience.utils.getCurrentExperienceProject)
local ChatSheetView = require(script.Parent.ChatSheetView)
local SharedFlags = require(parent.SharedFlags)
local FFlagBuildExperienceAnalytics = SharedFlags.FFlagBuildExperienceAnalytics
local FFlagBuildExperienceInstanceSelection = SharedFlags.FFlagBuildExperienceInstanceSelection

local FFlagBuildExperienceInGameCaptureToChat = SharedFlags.FFlagBuildExperienceInGameCaptureToChat
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local FFlagBuildExperienceInGameShellComposer = SharedFlags.FFlagBuildExperienceInGameShellComposer
local useGamePermissions = require(BuildExperience.useGamePermissions)
local FFlagBuildExperiencePromptQueue = require(BuildExperience.Flags.FFlagBuildExperiencePromptQueue)

local usePromptQueue =
	if FFlagBuildExperiencePromptQueue then require(BuildExperience.PromptQueue.usePromptQueue) else nil

local PromptQueueUiTypes = require(BuildExperience.PromptQueue.PromptQueueUiTypes)
local getPromptQueueViewKey = require(BuildExperience.PromptQueue.getPromptQueueViewKey)
local useKeepComposerFocusOnSend = require(BuildExperience.PromptQueue.useKeepComposerFocusOnSend)

local FFlagBuildChatSheetComposerOnlyBeforeFirstPrompt = require(BuildExperience.Flags.FFlagBuildChatSheetComposerOnlyBeforeFirstPrompt)
local getIsBottomSheet = require(BuildExperience.utils.getIsBottomSheet)
local FFlagBuildExperienceFTUXLandingCard = require(BuildExperience.Flags.FFlagBuildExperienceFTUXLandingCard)
local useIsNewBuildUser = require(BuildExperience.utils.useIsNewBuildUser)

local useChatSheetFundingRecovery = require(BuildExperience.Components.ChatSheet.useChatSheetFundingRecovery)

local function noop() end

local function getAttachmentSurface(): string -- 3 equivalent calls inferred from this helper
	return game.PlaceId == 0 and "app_shell_sheet" or "in_game_sheet"
end

local function useChatSheetViewModel(data)
	local onClose = data.onClose or noop
	local isOpen = data.isOpen == nil or data.isOpen
	local assistantBuildStore = GetAssistantBuildStore()
	local signalState = SignalsReact.useSignalState(assistantBuildStore.getIsDisabled)

	local signalState2
	if FFlagBuildChatSheetComposerOnlyBeforeFirstPrompt then
		signalState2 = SignalsReact.useSignalState(getIsBottomSheet)
	end

	local state
	local setState
	if FFlagBuildChatSheetComposerOnlyBeforeFirstPrompt then
		state, setState = React.useState({ isOpen = false, showsOnlyComposer = false })
	end
	local creatorAgentResumeStore = GetCreatorAgentResumeStore()
	local currentExperienceProject = getCurrentExperienceProject()
	local universeId = data.universeId or currentExperienceProject.universeId
	local placeId = data.placeId or currentExperienceProject.placeId
	local chatPermissions
	local isChatReadOnly = false
	local v = false
	if FFlagBuildCheckGamePermissions then
		local gamePermissions, v2 = useGamePermissions({ universeId = universeId })
		chatPermissions = gamePermissions
		isChatReadOnly = not gamePermissions.canEditOnBuild
		v = v2
	end

	local autoFocusComposer = data.autoFocusComposer == true
	local isPointer = Responsive.usePreferredInput() == Responsive.Input.Pointer
	local autoFocusComposer2 = autoFocusComposer or isPointer

	local chatSessionCore = useChatSessionCore({
		universeId = universeId,
		placeId = placeId,
		sessionId = data.sessionId,
		autoFocusComposer = autoFocusComposer2,
		focusComposerWhen = isOpen,
		hydrateHistoryWhen = isOpen,
		sendMessageWhen = not isChatReadOnly,
		onComposerTextChanged = data.onComposerTextChanged,
		enablesPromptQueue = if FFlagBuildExperiencePromptQueue then true else nil,
	})
	local v2
	if FFlagBuildExperiencePromptQueue then
		v2 = usePromptQueue(chatSessionCore, {
			universeId = universeId,
			isVisible = isOpen or FFlagBuildExperienceInGameShellComposer,
		})

		local onSend, onQueue = useKeepComposerFocusOnSend({
			enabled = v2 ~= nil,
			isOpen = isOpen,
			textBoxRef = chatSessionCore.textBoxRef,
			onSend = if v2 ~= nil then v2.onSend else chatSessionCore.sendMessage,
			onQueue = if v2 ~= nil then v2.onQueue else nil,
		})
		if v2 ~= nil then
			local clone = table.clone(v2)
			clone.onSend = onSend
			clone.onQueue = onQueue
			v2 = clone
		end
	end
	if FFlagBuildExperienceInGameShellComposer and FFlagBuildExperiencePromptQueue then
		local onPromptQueueChanged = data.onPromptQueueChanged

		local promptQueueViewKey = getPromptQueueViewKey(v2)

		local ref = React.useRef(v2)
		ref.current = v2

		local onEdit = React.useCallback(function(p: string)
			local current = ref.current
			if current ~= nil and current.onEdit ~= nil then
				current.onEdit(p)
			end
		end, {})

		React.useEffect(
			function()
				if onPromptQueueChanged ~= nil then
					local v
					if v2 ~= nil and (#v2.items > 0 or v2.isDispatching == true) then
						v = v2
						if v2.onEdit ~= nil then
							local clone = table.clone(v2)
							clone.onEdit = onEdit
							v = clone
						end
					end
					onPromptQueueChanged(v)
				end
			end,
			{
				promptQueueViewKey,
				onPromptQueueChanged,
				onEdit,
				if v2 ~= nil then v2.onRemove else nil,
				if v2 ~= nil then v2.onEdit ~= nil else nil,
				if v2 ~= nil then v2.onSteer else nil,
				if v2 ~= nil then v2.onMove else nil,
				if v2 ~= nil then v2.isEditDisabled else nil,
			}
		)
	end
	if FFlagBuildExperienceInGameShellComposer then
		local sum = #chatSessionCore.composerImages + #chatSessionCore.composerResourceAttachments
		local onComposerAttachmentCountChanged = data.onComposerAttachmentCountChanged
		React.useEffect(function()
			if onComposerAttachmentCountChanged ~= nil then
				onComposerAttachmentCountChanged(sum)
			end
		end, { sum, onComposerAttachmentCountChanged })
	end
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
	if FFlagBuildExperienceMonetizationNativeUI then
		useBuildPromptDraft(
			universeId,
			data.sessionId,
			chatSessionCore.setPrefilledComposerText,
			chatSessionCore.sendMessage,
			isOpen and not signalState,
			if FFlagBuildExperienceDeveloperProductContext then chatSessionCore else nil,
			if FFlagBuildChatAttachmentTelemetry then getAttachmentSurface() else nil -- inferred equivalent call
		)
	end
	local chatPlaytestFooter = useChatPlaytestFooter(chatSessionCore, "ChatSheetPlaytestCta")

	if FFlagBuildExperienceInstanceSelection then
		local playButtonStore = GetPlayButtonStore()

		local signalState3 = SignalsReact.useSignalState(playButtonStore.getPendingResourceAttachment)

		React.useEffect(
			function()
				if signalState3 == nil then
					return
				end
				local resourceAttachmentUri = chatTypes.getResourceAttachmentUri(signalState3)
				if chatSessionCore.findComposerResourceAttachmentIndexByUri(resourceAttachmentUri) == nil then
					if FFlagBuildChatAttachmentTelemetry then
						chatSessionCore.addComposerResourceAttachment(signalState3, getAttachmentSurface()) -- inferred equivalent call
					else
						chatSessionCore.addComposerResourceAttachment(signalState3)
					end
				end
				playButtonStore.setPendingResourceAttachment(nil)
			end,
			{
				signalState3,
				chatSessionCore.addComposerResourceAttachment,
				chatSessionCore.findComposerResourceAttachmentIndexByUri,
			}
		)
	end

	if FFlagBuildExperienceInGameCaptureToChat then
		local ref = React.useRef(nil)

		React.useEffect(
			function()
				if data.captureToAttach == nil or ref.current == data.captureToAttach then
					return
				end

				ref.current = data.captureToAttach
				local clone = table.clone(chatSessionCore.composerImages)
				if getRemainingImageAttachments(clone) == 0 then
					table.remove(clone, 1)
				end
				table.insert(clone, { capture = data.captureToAttach })
				if FFlagBuildChatAttachmentTelemetry then
					chatSessionCore.setComposerImages(clone, getAttachmentSurface()) -- inferred equivalent call
				else
					chatSessionCore.setComposerImages(clone)
				end
				if data.onCaptureAttached ~= nil then
					data.onCaptureAttached()
				end
			end,
			{
				data.captureToAttach,
				data.onCaptureAttached,
				chatSessionCore.composerImages,
				chatSessionCore.setComposerImages,
			}
		)
	end

	local onOpenChat = noop
	if FFlagBuildExperienceAnalytics then
		local composerText, setComposerText = React.useState(nil)

		onOpenChat = React.useCallback(function(composerText: string)
			chatSessionCore.setComposerText(composerText)
			setComposerText(composerText)
		end, { chatSessionCore.setComposerText })

		React.useEffect(function()
			if composerText == nil then
				return
			end

			chatSessionCore.setComposerText(composerText)
			if chatSessionCore.sendMessage() then
				setComposerText(nil)
			end
		end, { composerText, chatSessionCore.sendMessage, chatSessionCore.setComposerText })
	end

	React.useEffect(function()
		if isOpen and signalState then
			onClose()
		end
	end, { isOpen, signalState, onClose })

	React.useEffect(function()
		if not isOpen then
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
	end, { creatorAgentResumeStore, isOpen, universeId, data.sessionId })

	local showsOnlyComposer = false
	if FFlagBuildChatSheetComposerOnlyBeforeFirstPrompt then
		if isOpen then
			showsOnlyComposer = (not state.isOpen or state.showsOnlyComposer)
				and signalState2
				and #chatSessionCore.messages == 0
				and not chatSessionCore.canStopAssistantResponse
		else
			showsOnlyComposer = state.showsOnlyComposer
		end
		if isOpen ~= state.isOpen or showsOnlyComposer ~= state.showsOnlyComposer then
			setState({ isOpen = isOpen, showsOnlyComposer = showsOnlyComposer })
		end
	end

	local creatorCreditRecovery
	if FFlagBuildExperienceModelPicker then
		creatorCreditRecovery = useChatSheetFundingRecovery(
			chatSessionCore, modelPicker, universeId, placeId, data.sessionId, isOpen
		)
	end

	local isNewBuildUser = if FFlagBuildExperienceFTUXLandingCard then useIsNewBuildUser() else nil

	local getDictationTelemetryGranularity
	if FFlagBuildExperienceComposerDictation or FFlagBuildChatAttachmentTelemetry then
		getDictationTelemetryGranularity = useDictationTelemetryGranularity(
			universeId,
			placeId,
			chatSessionCore.currentSessionId or data.sessionId
		)
	end

	return {
		dictationSurface = if FFlagBuildExperienceComposerDictation or FFlagBuildChatAttachmentTelemetry
			then game.PlaceId == 0 and "app_shell_sheet" or "in_game_sheet"
			else nil,

		getDictationTelemetryGranularity = getDictationTelemetryGranularity,
		isOpen = isOpen,
		creatorCreditRecovery = creatorCreditRecovery,
		onClose = onClose,
		snapPoints = data.snapPoints,
		defaultSnapPointIndex = data.defaultSnapPointIndex,
		showsOnlyComposer = if FFlagBuildChatSheetComposerOnlyBeforeFirstPrompt then showsOnlyComposer else nil,
		messages = chatSessionCore.messages,
		localToolActions = chatSessionCore.localToolActions,
		answerForm = chatSessionCore.answerForm,
		onSubmitAnswerText = chatSessionCore.submitAnswerText,
		clockBinding = chatSessionCore.clockBinding,
		onPlaytest = chatPlaytestFooter.onPlaytest,
		isPlaytestLoading = chatPlaytestFooter.isPlaytestLoading,
		isHistoryLoading = chatSessionCore.isHistoryLoading or v,
		isNewBuildUser = isNewBuildUser,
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
		onAddComposerPastedText = if FFlagBuildChatPasteAsAttachment then chatSessionCore.addComposerPastedText else nil,
		onAddComposerPickedTextFiles =
			if FFlagBuildChatAttachTextFiles then chatSessionCore.addComposerPickedTextFiles else nil,

		onAddComposerPickedImages = if FFlagBuildChatAttachPhotos then chatSessionCore.addComposerPickedImages else nil,
		onRemoveComposerResourceAttachment = chatSessionCore.removeComposerResourceAttachmentAtIndex,
		isComposerSendBlocked = chatSessionCore.isComposerSendBlocked,
		textBoxRef = chatSessionCore.textBoxRef,
		isAssistantResponding = chatSessionCore.isAssistantResponding,
		canStopAssistantResponse = chatSessionCore.canStopAssistantResponse,
		canSendWhileResponding = chatSessionCore.canSendWhileResponding,
		isChatReadOnly = isChatReadOnly,
		chatPermissions = chatPermissions,
		onSend = if v2 ~= nil then v2.onSend else chatSessionCore.sendMessage,
		onStop = chatSessionCore.stopAssistantResponse,
		promptQueue = v2,
		onOpenChat = onOpenChat,
		topBarPillMenuTarget = data.topBarPillMenuTarget,
		onComposerSelectionActivated = data.onComposerSelectionActivated,
		onComposerCaptureActivated = data.onComposerCaptureActivated,
	}
end

return useChatSheetViewModel