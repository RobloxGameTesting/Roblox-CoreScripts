local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local FFlagBuildChatPasteAsAttachment = require(BuildExperience.Flags.FFlagBuildChatPasteAsAttachment)
local FFlagBuildChatAttachTextFiles = require(BuildExperience.Flags.FFlagBuildChatAttachTextFiles)
local FFlagBuildChatLimitAndroidComposerText = require(BuildExperience.Flags.FFlagBuildChatLimitAndroidComposerText)
local FFlagBuildChatAttachPhotos = require(BuildExperience.Flags.FFlagBuildChatAttachPhotos)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local FFlagBuildChatPasteDetectedTelemetry = require(BuildExperience.Flags.FFlagBuildChatPasteDetectedTelemetry)
local FIntBuildChatPasteDetectedMinCharacters = require(BuildExperience.Flags.FIntBuildChatPasteDetectedMinCharacters)
local FFlagBuildChatPromptAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatPromptAttachmentTelemetry)
local FFlagBuildChatCaptureUploadConsistency = require(BuildExperience.Flags.FFlagBuildChatCaptureUploadConsistency)
local FFlagBuildChatKeepSentImagePreviews = require(BuildExperience.Flags.FFlagBuildChatKeepSentImagePreviews)
local FIntBuildChatPhotoMaxFileBytes = require(BuildExperience.Flags.FIntBuildChatPhotoMaxFileBytes)
local FFlagBuildExperienceChatOpenId = require(BuildExperience.Flags.FFlagBuildExperienceChatOpenId)

local FFlagBuildExperiencePaywallBlockTelemetry = require(BuildExperience.Flags.FFlagBuildExperiencePaywallBlockTelemetry)

local FFlagBuildExperiencePromptIsInExperienceTelemetry = require(BuildExperience.Flags.FFlagBuildExperiencePromptIsInExperienceTelemetry)
local buildAppStorageKey = game:GetEngineFeature("BuildAppStorageKey")

local FFlagBuildExperiencePrefillSkipsDraftPersist = require(BuildExperience.Flags.FFlagBuildExperiencePrefillSkipsDraftPersist)

local MessageBusService = game:GetService("MessageBusService")
local AppLifecycleObserverService = game:GetService("AppLifecycleObserverService")

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)
local UniverseCreate = require(parent.DataHydration.UniverseCreate)
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local LocalizationRoactContext = require(parent.Localization).LocalizationRoactContext
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local FFlagBuildExperienceChatAccordionScrollAnchor = require(BuildExperience.Flags.FFlagBuildExperienceChatAccordionScrollAnchor)
local FFlagBuildAdUpsell = require(BuildExperience.Flags.FFlagBuildAdUpsell)
local FFlagBuildExperienceLibrary = SharedFlags.FFlagBuildExperienceLibrary
local FFlagBuildExperiencePromptFailureTelemetry = SharedFlags.FFlagBuildExperiencePromptFailureTelemetry
local FFlagBuildExperiencePromptQueue = require(BuildExperience.Flags.FFlagBuildExperiencePromptQueue)
local FFlagBuildExperienceNewGameChatDraft = require(BuildExperience.Flags.FFlagBuildExperienceNewGameChatDraft)
local FFlagBuildExperienceRestoreStoppedPrompt = require(BuildExperience.Flags.FFlagBuildExperienceRestoreStoppedPrompt)
local FFlagBuildExperienceResumeAfterStop = require(BuildExperience.Flags.FFlagBuildExperienceResumeAfterStop)
local FFlagBuildExperienceOpenTurnResume = require(BuildExperience.Flags.FFlagBuildExperienceOpenTurnResume)

local chatConstants = require(script.Parent.chatConstants)
local chatTypes = require(script.Parent.chatTypes)
local pastedTextAttachment = require(script.Parent.pastedTextAttachment)
local pickedImageAttachment = require(script.Parent.pickedImageAttachment)
local pickedTextFileAttachment = require(script.Parent.pickedTextFileAttachment)
local getRemainingImageAttachments = require(script.Parent.getRemainingImageAttachments)
local useAttachmentLoadErrorText = require(script.Parent.useAttachmentLoadErrorText)
local getRemainingResourceAttachments = require(script.Parent.getRemainingResourceAttachments)
local getPasteOutcome = require(script.Parent.getPasteOutcome)
local getPhotoAttachmentFlow = require(BuildExperience.FilePicker.getPhotoAttachmentFlow)
local readTextFileAsync = require(BuildExperience.FilePicker.readTextFileAsync)
local startPickedImageUpload = require(BuildExperience.FilePicker.startPickedImageUpload)
local creatorAgentChat = require(script.Parent.creatorAgentChat)
local ftuxChipSelection = require(script.Parent.ftuxChipSelection)
local FFlagSendTemplateContextWithPrompt = require(BuildExperience.Flags.FFlagSendTemplateContextWithPrompt)
local getNewGameChatDraftKey = require(script.Parent.getNewGameChatDraftKey)
local limitComposerText = require(script.Parent.limitComposerText)
local parseSessionStream = require(script.Parent.parseSessionStream)
local cancelledTurnResume = require(script.Parent.cancelledTurnResume)
local hasPendingLocalToolResponse = require(script.Parent.hasPendingLocalToolResponse)
local PromptQueueSenderTypes = require(BuildExperience.PromptQueue.PromptQueueSenderTypes)
local FFlagBuildExperienceInGameShellComposer = SharedFlags.FFlagBuildExperienceInGameShellComposer
local getActiveAnswerForm = require(script.Parent.getActiveAnswerForm)
local sessionPromptMessageFilter = require(script.Parent.sessionPromptMessageFilter)
local useAgentRollbackRequest = require(script.Parent.useAgentRollbackRequest)
local useChatScroll = require(script.Parent.useChatScroll)
local buildAgentRollbackPrompt = require(BuildExperience.utils.buildAgentRollbackPrompt)
local beginBuildModelSend = require(script.Parent.beginBuildModelSend)
local useBuildModelSession = require(script.Parent.useBuildModelSession)
local ModelPickerTypes = require(BuildExperience.Components.ModelPicker.ModelPickerTypes)
local GetBuildCreatorCreditRefreshStore = require(BuildExperience.Stores.GetBuildCreatorCreditRefreshStore)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local CreatorCredit = require(parent.DataHydration.CreatorCredit)
local GetBuildModelSelectionStore = require(BuildExperience.Stores.GetBuildModelSelectionStore)
local GetAgentRollbackRequestStore = require(BuildExperience.Stores.GetAgentRollbackRequestStore)
local GetPlaytestLoadingStore = require(parent.BuildExperiencePlaytestLaunch.GetPlaytestLoadingStore)
local createPlaytestLoadingStore = require(parent.BuildExperiencePlaytestLaunch.createPlaytestLoadingStore)
local getDefaultTemplatePlaceId = require(BuildExperience.utils.getDefaultTemplatePlaceId)
local launchPlaytestWithLoadingState = require(parent.BuildExperiencePlaytestLaunch.launchPlaytestWithLoadingState)
local enabled = CreatorAgentChat.experimentOverride.isEnabled()

local useBuildInternalTesting =
	if FFlagBuildExperienceModelPicker and enabled then require(script.Parent.useBuildInternalTesting) else nil

local BuildAppStorage = if buildAppStorageKey then require(BuildExperience.Storage.BuildAppStorage) else nil

local uploadCaptureAsync = require(BuildExperience.utils.uploadCaptureAsync)

local Debug = CreatorAgentChat.debug
local RequestFailureKind = CreatorAgentChat.RequestFailureKind
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local attachmentTelemetry = require(BuildExperience.Telemetry.attachmentTelemetry)
local getAttachmentEventParameters = require(BuildExperience.Telemetry.getAttachmentEventParameters)
local useChatSessionTelemetryGranularity = require(BuildExperience.Telemetry.useChatSessionTelemetryGranularity)
local getPromptStartParameters = require(BuildExperience.Telemetry.getPromptStartParameters)
local reportPickedImageUploadFinished = require(BuildExperience.Telemetry.reportPickedImageUploadFinished)
local signal = Signals.createSignal(false)
local function noopSetAgentSpecVersion(_: string?) end

local _ = {
	CreateUniverse = "create_universe",
	ConfigureUniverse = "configure_universe",
}

local errorCodeSet = {
	[CreatorAgentChat.ErrorCodes.OutOfCredits] = true,
	[CreatorAgentChat.ErrorCodes.InsufficientFunds] = true,
	[CreatorAgentChat.ErrorCodes.Forbidden] = true,
	[CreatorAgentChat.ErrorCodes.PayloadTooLarge] = true,
	[CreatorAgentChat.ErrorCodes.InvalidParams] = true,
}

local signal2 = Signals.createSignal(nil)

local v = { current = nil }
local function ignoreHasComposerText(_: boolean) end

local function ignoreSentImages(_) end

local function buildPromptBlocks(text: string, items, items2)
	local result = {}
	if text ~= "" then
		table.insert(result, { type = "text", text = text })
	end
	for _, item in items2 do
		if item.type == "resource_link" then
			table.insert(result, {
				type = item.type,
				uri = item.uri,
				name = item.name,
				mimeType = item.mimeType,
			})
		else
			table.insert(result, {
				type = item.type,
				resource = {
					uri = item.resource.uri,
					text = item.resource.text,
					blob = nil,
					mimeType = item.resource.mimeType,
				},
			})
		end
	end
	local result2 = {}
	for _, item in items do
		local uri = item.uri
		table.insert(result, { type = "image", uri = uri })
		table.insert(result2, {
			capture = item.capture,

			attachmentId = if FFlagBuildChatPromptAttachmentTelemetry then item.id or item.attachmentId else nil,
			uri = uri,
			uploadStatus = "uploaded",
			previewContent = if FFlagBuildChatAttachPhotos then item.previewContent else nil,
			aspectRatio = if FFlagBuildChatAttachPhotos then item.aspectRatio else nil,
		})
	end
	return result, result2
end

local messageId = MessageBusService:GetMessageId("Game", "onGameLeave")
local options = {
	submittedToolCallIds = {},
	askUserByToolCallId = {},
	planByToolCallId = {},
	devProductByToolCallId = {},
}
local options2 = {
	onAnswerSelectedByToolCallId = {},
	onAnswerConfirmedByToolCallId = {},
	onAnswerBackByToolCallId = {},
	onPlanAcceptedByToolCallId = {},
	onDevProductApprovedByToolCallId = {},
	onDevProductRejectedByToolCallId = {},
}
local signal3 = Signals.createSignal(options)
local signal4 = Signals.createSignal(options2)
local signal5 = Signals.createSignal(nil)
local signal6 = Signals.createSignal({
	session = nil,
	sessionId = nil,
	events = {},
})

local function sessionOwnerMatches(p, session, sessionId: string?): boolean -- 9 equivalent calls inferred from this helper
	if p == nil or p.session ~= session then
		return false
	end
	if sessionId == nil or sessionId == "" then
		return true
	end
	return p.sessionId == sessionId or p.sessionId == nil and p.session.getCasSessionId() == sessionId
end

local function isEvolvingAdUpsellScope(current, universeId: number?, sessionId: string?): boolean -- 1 equivalent call inferred from this helper
	local flag = current.universeId == nil or universeId == nil or current.universeId == universeId
	local flag2 = current.sessionId == nil or sessionId == nil or current.sessionId == sessionId
	return flag and flag2
end

local function getCompletedTurnSequenceId(message) -- 1 equivalent call inferred from this helper
	if
		message.kind ~= "assistant_turn"
		or not message.isDone
		or message.isOptimisticallyCancelled == true
		or message.turnState == nil
	then
		return nil
	end
	return message.endSequenceId or message.startSequenceId
end

local function getTurnId(message) -- 1 equivalent call inferred from this helper
	local turnFeedbackIds = message.turnFeedbackIds
	if turnFeedbackIds == nil or typeof(turnFeedbackIds) == "function" then
		return nil
	end
	return turnFeedbackIds.turnId
end

local function noteLiveAdUpsellTurns(current, messages)
	for _, message in messages do
		if message.kind == "assistant_turn" and message.startSequenceId ~= nil then
			local turnId = getTurnId(message) -- inferred equivalent call
			local flag = turnId ~= nil and current.liveTurnIds[turnId] == true
			local historyWatermarkSequenceId = current.historyWatermarkSequenceId
			local flag2 = not message.isDone
				and historyWatermarkSequenceId ~= nil
				and historyWatermarkSequenceId < message.startSequenceId
			if flag or flag2 then
				current.liveTurnStartSequenceIds[message.startSequenceId] = true
			end
		end
	end
end

local function trimMessage(current: string) -- 3 equivalent calls inferred from this helper
	return string.gsub(current, "^%s*(.-)%s*$", "%1")
end

local function scheduleComposerAutoFocus(ref, callback) -- 1 equivalent call inferred from this helper
	local count = 8
	local function tryFocus()
		if callback() then
			return
		end
		local current = ref.current
		if current then
			current.focus()
			return
		end
		count -= 1
		if count > 0 then
			task.delay(0, tryFocus)
		end
	end
	task.defer(tryFocus)
end

local function getResumeSessionKey(session) -- 1 equivalent call inferred from this helper
	local casSessionId = session.getCasSessionId()
	if typeof(casSessionId) == "string" and casSessionId ~= "" then
		return casSessionId
	end
	local universeId = session.universeId
	local placeId = session.placeId
	if universeId ~= nil and placeId ~= nil then
		return `{universeId}:{placeId}`
	end
	return nil
end

local function getLiveAssistantMessage(
	state,
	createUniverseOnFirstPrompt: boolean?,
	session,
	state2,
	setupErrorText: string?
) -- 1 equivalent call inferred from this helper
	local flag = createUniverseOnFirstPrompt == true and session == nil and state2 ~= nil
	if state == nil and not flag then
		return nil
	end
	return { setupErrorText = setupErrorText }
end

local function useChatSessionCore(data)
	if FFlagBuildExperienceModelPicker then
		React.useEffect(function()
			return GetBuildCreatorCreditRefreshStore(false).acquire()
		end, {})
	end
	local localizationRoact = React.useContext(LocalizationRoactContext)
	local formatted = localizationRoact:Format(LocalizationStrings.CHAT_CREATE_UNIVERSE_ERROR)
	local formatted2 = localizationRoact:Format(LocalizationStrings.CHAT_CAPTURE_UPLOAD_ERROR)
	local accountId
	if FFlagBuildExperienceModelPicker then
		accountId = SignalsReact.useSignalState(LocalUserIdStore.getCurrentUserId)
	end
	local state, setState = React.useState(nil)
	local state2, setState2 = React.useState(nil)
	local state3
	if FFlagBuildExperienceModelPicker and state ~= nil and state.accountId ~= accountId then
		state3 = nil
	else
		state3 = state
	end

	local state4
	if FFlagBuildExperienceModelPicker and state2 ~= nil and state2.accountId ~= accountId then
		state4 = nil
	else
		state4 = state2
	end

	local ref = React.useRef(true)
	local callback = React.useCallback(function()
		return ref.current
	end, { ref })
	local current = false
	if FFlagBuildExperiencePromptQueue then
		local ref2 = React.useRef(data.enablesPromptQueue == true)
		current = ref2.current
	end
	local placeId = data.placeId
	local universeId = data.universeId
	local sessionId = data.sessionId
	if state3 ~= nil then
		placeId = state3.placeId
		universeId = state3.universeId
		sessionId = state3.sessionId
	end
	if
		(sessionId == nil or sessionId == "")
		and state4 ~= nil
		and state4.universeId == universeId
		and state4.placeId == placeId
	then
		sessionId = state4.sessionId
	end
	local hydrateHistoryWhen = data.hydrateHistoryWhen == nil or data.hydrateHistoryWhen
	local v2 = data.sendMessageWhen == nil or data.sendMessageWhen
	local isLibraryChat = FFlagBuildExperienceLibrary and data.isLibraryChat == true

	local ref2 = if FFlagSendTemplateContextWithPrompt then React.useRef(nil) else nil

	local current2 = false
	if FFlagBuildAdUpsell then
		local ref3 = React.useRef(data.trackAdUpsellTurns == true)
		current2 = ref3.current
	end
	local creatorAgentChatStore = CreatorAgentChat.getCreatorAgentChatStore()
	local agentRollbackRequestStore = GetAgentRollbackRequestStore()

	local session = React.useMemo(function()
		if universeId == nil then
			return nil
		end
		return creatorAgentChatStore.getSessionForProject(universeId, placeId, sessionId)
	end, { universeId, placeId, sessionId, creatorAgentChatStore, accountId })
	if FFlagSendTemplateContextWithPrompt then
		React.useLayoutEffect(function()
			local current = ref2.current
			if current ~= nil and current.session ~= session then
				ref2.current = nil
			end
		end, { session })
	end

	React.useLayoutEffect(function()
		if session == nil or sessionId == nil or sessionId == "" then
			return
		end
		session.setCasSessionId(sessionId)
	end, { session, sessionId })

	local result
	local v3
	local state5 = false
	local setState3
	if FFlagBuildExperienceModelPicker then
		local ref3 = React.useRef(true)
		v3 = ref3

		React.useLayoutEffect(function()
			ref3.current = true
			return function()
				ref3.current = false
			end
		end, { ref3 })

		result = React.useMemo(
			function()
				return { pending = false, mounted = true }
			end,
			{ accountId, data.modelSelectionDraftId, data.universeId, data.placeId, data.sessionId }
		)
		state5, setState3 = React.useState(false)
		local v4 = result
		local setState4 = setState3

		React.useLayoutEffect(function()
			v4.mounted = true
			setState4(false)
			return function()
				v4.mounted = false
			end
		end, { v4, setState4 })
	end

	local buildModelSession
	if FFlagBuildExperienceModelPicker then
		buildModelSession = useBuildModelSession(universeId, data.modelSelectionDraftId, session)
	end

	local result2 = React.useMemo(function()
		if session == nil then
			return signal6
		end
		return (Signals.createComputed(
			function(p)
				return {
					session = session,
					sessionId = session.getCasSessionId(),
					events = session.getMergedHistory(p),
				}
			end
		))
	end, { session })
	local signalState = SignalsReact.useSignalState(result2)
	local casSessionId = if session ~= nil then session.getCasSessionId() else nil
	local serverQueueCapability
	local v4
	local callback2
	if FFlagBuildExperiencePromptQueue then
		local result3 = React.useMemo(function()
			if session == nil then
				return signal2
			end
			return session.getQueueCapability
		end, { session })

		serverQueueCapability = SignalsReact.useSignalState(result3)

		local ref3 = React.useRef(nil)
		v4 = ref3

		callback2 = React.useCallback(function(current)
			ref3.current = current
		end, {})
	end
	local agentSpecVersion
	local setAgentSpecVersion = noopSetAgentSpecVersion
	local pendingExperimentKey
	local v5
	local internalTesting
	if FFlagBuildExperienceModelPicker and enabled then
		internalTesting, pendingExperimentKey = useBuildInternalTesting(
			if buildModelSession ~= nil then buildModelSession.entry else nil,
			session,
			data.sessionId
		)
		agentSpecVersion = if internalTesting ~= nil then internalTesting.previewHash else nil
		setAgentSpecVersion = function(p: string?)
			if internalTesting ~= nil then
				internalTesting.onSelect()
				internalTesting.onSaveSpec(p, internalTesting.previewSpecName)
			end
		end
	elseif enabled then
		local ref3 = React.useRef(nil)
		if ref3.current == nil then
			ref3.current = CreatorAgentChat.experimentOverride.createPendingKey()
		end
		local refCurrent = ref3.current
		pendingExperimentKey = refCurrent

		local ref4 = React.useRef(false)
		v5 = ref4
		local key = CreatorAgentChat.experimentOverride.getKey(casSessionId) or refCurrent

		local stateSignal = React.useMemo(function()
			return CreatorAgentChat.experimentOverride.getStateSignal(key)
		end, { key })

		local signalState2 = SignalsReact.useSignalState(stateSignal)
		agentSpecVersion = signalState2.specVersion

		setAgentSpecVersion = React.useCallback(function(value: string?)
			local casSessionId = if session ~= nil then session.getCasSessionId() else nil
			local v = CreatorAgentChat.experimentOverride.getKey(casSessionId)
			if v == nil then
				v = refCurrent
				ref4.current = true
				if session ~= nil then
					session.setPendingExperimentKey(refCurrent)
				end
			end
			CreatorAgentChat.experimentOverride.set(v, value)
		end, { session, refCurrent })

		React.useEffect(function()
			if session == nil or not ref4.current then
				return
			end
			session.setPendingExperimentKey(refCurrent)
		end, { session, refCurrent })

		React.useEffect(function()
			return function()
				CreatorAgentChat.experimentOverride.clear(refCurrent)
			end
		end, { refCurrent })
	end

	local events =
		if signalState.session == session and signalState.sessionId == casSessionId then signalState.events else {}
	local flag = sessionId ~= nil and sessionId ~= "" or universeId ~= nil and universeId ~= 0
	local isLoading = hydrateHistoryWhen
		and session ~= nil
		and flag
		and not (session.hasLoadedHistory() and #events > 0)

	local state6, setState4 = React.useState(function()
		return {
			session = session,
			sessionId = sessionId,
			universeId = universeId,
			hydrateHistoryWhen = hydrateHistoryWhen,
			isLoading = isLoading,
		}
	end)
	local flag2 = state6 ~= nil
		and state6.session == session
		and state6.sessionId == sessionId
		and state6.universeId == universeId
		and state6.hydrateHistoryWhen == hydrateHistoryWhen

	local isHistoryHydrationComplete = if flag2 then not state6.isLoading else not isLoading

	local isHistoryLoading = not isHistoryHydrationComplete
		or session ~= nil and session.getNextHistoryPageToken() ~= nil

	local state7, setState5 = React.useState(nil)

	local state8
	local setState6
	local fn = ignoreSentImages
	if FFlagBuildChatKeepSentImagePreviews then
		state8, setState6 = React.useState({})

		fn = React.useCallback(function(items)
			local list = {}
			for _, item in items do
				if item.capture ~= nil or item.previewContent ~= nil then
					table.insert(list, item)
				end
			end
			if #list > 0 then
				setState6(function(p)
					local clone = table.clone(p)
					for _, item in list do
						clone[item.uri] = item
					end
					return clone
				end)
			end
		end, {})
	end

	local state9, setState7 = React.useState(nil)

	React.useEffect(function()
		setState7(nil)
	end, { session, sessionId })

	local state10 = if sessionOwnerMatches(state9, session, sessionId) then state9 else nil -- inferred equivalent call
	local state11, setState8 = React.useState(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)
	local ref5 = React.useRef(0)
	local ref6
	local state12 = false
	local setState9
	if FFlagBuildExperienceModelPicker then
		ref6 = React.useRef(nil)

		state12, setState9 = React.useState(false)
		local ref7 = ref6
		local setState10 = setState9

		React.useLayoutEffect(
			function()
				if
					enabled
					and ref7.current ~= nil
					and not ref7.current.started
					and ref4.current ~= nil
					and data.sessionId ~= nil
					and data.sessionId ~= ""
					and ref4.current.sessionId ~= data.sessionId
				then
					ref7.current.attempt.release()
					ref7.current = nil
				end
				if ref7.current == nil then
					setState10(false)
					setState5(nil)
				end
				return function()
					local current = ref7.current
					if current ~= nil and (not current.started or not current.attempt.isCurrent()) then
						current.attempt.release()
						ref7.current = nil
						if current.onTerminal ~= nil then
							current.onTerminal()
						end
					end
				end
			end,
			{
				if buildModelSession ~= nil then buildModelSession.entry else nil,
				data.sessionId,
				setState10,
				setState5,
			}
		)
	end

	local ref7 = React.useRef(nil)

	local callback3 = React.useCallback(
		function(current, session)
			assert(current == nil or session ~= nil, "Active turns require an owning session")
			ref3.current = current
			if current ~= nil then
				ref4.current = {
					session = session,
					sessionId = session.getCasSessionId(),
				}
			else
				ref4.current = nil
			end

			setState8(current)
		end,
		{ setState8 }
	)
	local state13 = if sessionOwnerMatches(ref4.current, session, sessionId) then state11 else nil -- inferred equivalent call

	local v6 = if state13 ~= nil then state13.getOptimisticLocalTools else signal3

	local v7 = if state13 ~= nil then state13.getLocalToolActions else signal4

	local v8 = if state13 ~= nil then state13.getSetupErrorText else signal5

	local optimisticLocalTools = SignalsReact.useSignalState(v6)
	local signalState2 = SignalsReact.useSignalState(v7)
	local signalState3 = SignalsReact.useSignalState(v8)

	local setupErrorText = if signalState3 ~= nil then localizationRoact:Format(signalState3) else signalState3

	local liveAssistantMessage = React.useMemo(
		function()
			return getLiveAssistantMessage(state13, data.createUniverseOnFirstPrompt, session, state7, setupErrorText) -- inferred equivalent call
		end,
		{
			state13,
			data.createUniverseOnFirstPrompt,
			state7,
			session,
			setupErrorText,
		}
	)

	local sessionStream = React.useMemo(
		function()
			return parseSessionStream(events, {
				sessionId = session ~= nil and session.getCasSessionId() or sessionId,
				universeId = if session ~= nil then session.universeId else universeId,
				placeId = if session ~= nil then session.placeId else placeId,
				optimisticLocalTools = optimisticLocalTools,
				pendingUserMessage = if state7 ~= nil and sessionPromptMessageFilter.shouldOptimisticallyDisplay(state7.text)
					then state7.text
					else nil,

				pendingUserImages = if state7 ~= nil and sessionPromptMessageFilter.shouldOptimisticallyDisplay(state7.text)
					then state7.images
					else nil,

				pendingUserResourceAttachments = if state7 ~= nil and sessionPromptMessageFilter.shouldOptimisticallyDisplay(state7.text)
					then state7.resourceAttachments
					else nil,

				pendingUserMessageAfterSequenceId = if state7 ~= nil then state7.afterSequenceId else nil,

				liveAssistantMessage = liveAssistantMessage,
				optimisticCancelledStartSequenceId = if state10 ~= nil then state10.startSequenceId else nil,

				sentImagesByUri = if FFlagBuildChatKeepSentImagePreviews then state8 else nil,
			})
		end,
		{
			events,
			session,
			sessionId,
			universeId,
			placeId,
			optimisticLocalTools,
			state7,
			liveAssistantMessage,
			state10,
			if FFlagBuildChatKeepSentImagePreviews then state8 else nil,
		}
	)
	local ref8
	if current2 then
		ref8 = React.useRef({
			isInitialized = false,
			universeId = universeId,
			sessionId = session ~= nil and session.getCasSessionId() or sessionId,
			historyWatermarkSequenceId = sessionStream.latestSequenceId,
			lastProcessedSequenceId = nil,
			liveTurnIds = {},
			liveTurnStartSequenceIds = {},
		})
	end
	local callback4
	if ref8 ~= nil then
		callback4 = React.useCallback(function(key: number?)
			if key ~= nil then
				ref8.current.liveTurnIds[key] = true
			end
		end, { ref8 })
	end

	local messages = sessionStream.messages
	local hasNextHistoryPageToken = session ~= nil and session.getNextHistoryPageToken() ~= nil
	local v9 = session == nil or not flag or session.hasLoadedHistory()

	local v10 = isHistoryHydrationComplete and v9 and (session == nil or #messages > 0 or not hasNextHistoryPageToken)
	local isHistoryExhausted = v10 and not hasNextHistoryPageToken
	local subagentTaskState = sessionStream.subagentTaskState
	local includesPublishTool = sessionStream.includesPublishTool
	local message = messages[#messages]
	local result3 = React.useMemo(
		function()
			if placeId ~= nil then
				return agentRollbackRequestStore.getIsPendingForPlaceId(placeId)
			end
			return signal
		end,
		{
			placeId,
			agentRollbackRequestStore,
		}
	)
	local signalState4 = SignalsReact.useSignalState(result3)
	local isAssistantResponding = state13 ~= nil
		or message ~= nil and message.kind == "assistant_turn" and not message.isDone
		or FFlagBuildExperienceOpenTurnResume and sessionStream.hasOpenTurn
		or signalState4

	local pendingLocalToolResponse = isAssistantResponding
		and not signalState4
		and hasPendingLocalToolResponse(optimisticLocalTools)

	local activeTurnState = sessionStream.activeTurnState
	React.useEffect(function()
		if state13 == nil or activeTurnState == nil then
			return
		end
		state13.syncFromTurnState(activeTurnState)
	end, { state13, activeTurnState })

	if current2 then
		React.useEffect(
			function()
				local onAssistantTurnCompleted = data.onAssistantTurnCompleted

				local currentRef = ref8
				local sessionUniverseId = session ~= nil and session.universeId or universeId
				local sessionId2 = session ~= nil and session.getCasSessionId() or sessionId
				local current = currentRef.current
				if isEvolvingAdUpsellScope(current, sessionUniverseId, sessionId2) then -- inferred equivalent call
					current.universeId = sessionUniverseId or current.universeId
					current.sessionId = sessionId2 or current.sessionId
				else
					current = {
						isInitialized = false,
						universeId = sessionUniverseId,
						sessionId = sessionId2,
						historyWatermarkSequenceId = sessionStream.latestSequenceId,
						lastProcessedSequenceId = nil,
						liveTurnIds = {},
						liveTurnStartSequenceIds = {},
					}
					currentRef.current = current
				end

				if not v10 then
					current.historyWatermarkSequenceId = current.historyWatermarkSequenceId
						or sessionStream.latestSequenceId
					noteLiveAdUpsellTurns(current, messages)
					return
				end

				if not current.isInitialized then
					current.isInitialized = true
					noteLiveAdUpsellTurns(current, messages)
					local minIndex
					for i in current.liveTurnStartSequenceIds do
						if minIndex == nil or i < minIndex then
							minIndex = i
						end
					end
					if minIndex ~= nil then
						current.lastProcessedSequenceId = minIndex - 1
					else
						current.lastProcessedSequenceId = current.historyWatermarkSequenceId
							or sessionStream.latestSequenceId
					end
					current.liveTurnIds = {}
					current.liveTurnStartSequenceIds = {}
				end

				if sessionUniverseId == nil or sessionUniverseId == 0 then
					return
				end
				local lastProcessedSequenceId = current.lastProcessedSequenceId or -1
				for _, message in messages do
					local completedTurnSequenceId = getCompletedTurnSequenceId(message) -- inferred equivalent call
					if completedTurnSequenceId == nil or completedTurnSequenceId <= lastProcessedSequenceId then
						continue
					end

					if onAssistantTurnCompleted ~= nil then
						onAssistantTurnCompleted({
							universeId = sessionUniverseId,
							sessionId = message.sessionId or sessionId2,
							turnState = message.turnState,
							latestSequenceId = completedTurnSequenceId,
						})
					end
					current.lastProcessedSequenceId = completedTurnSequenceId
					lastProcessedSequenceId = completedTurnSequenceId
				end
			end,
			{
				data.onAssistantTurnCompleted,
				session,
				universeId,
				sessionId,
				v10,
				messages,
				sessionStream.latestSequenceId,
			}
		)
	end

	local composerText, setComposerText = React.useBinding("")

	local state14 = false
	local fn2 = ignoreHasComposerText
	if FFlagBuildExperiencePromptQueue then
		state14, fn2 = React.useState(false)
	end
	local state15, setState10 = React.useState(nil)

	local state16, setState11 = React.useState(false)
	local callback5 = React.useCallback(function(p: string?)
		setState10(p)
		setState11(false)
	end, {})
	local callback6 = React.useCallback(function(p: string)
		setState10(p)
		setState11(true)
	end, {})
	local ref9 = React.useRef("")
	local v11
	if FFlagBuildExperienceInGameShellComposer then
		local ref10 = React.useRef(data.onComposerTextChanged)
		ref10.current = data.onComposerTextChanged
		v11 = ref10
	end
	local ref10 = React.useRef("")

	local ref11 = if FFlagBuildExperiencePrefillSkipsDraftPersist and buildAppStorageKey then React.useRef(nil) else nil

	local ref12 = React.useRef(nil)
	local ref13 = React.useRef(casSessionId)
	local ref14 = React.useRef(nil)
	ref13.current = casSessionId

	local flag3 = data.createUniverseOnFirstPrompt == true and universeId == nil
	local createUniverseOnFirstPrompt = data.createUniverseOnFirstPrompt == true
	local ref15 = { current = createUniverseOnFirstPrompt }
	if FFlagBuildExperienceNewGameChatDraft then
		ref15 = React.useRef(createUniverseOnFirstPrompt)
	end

	ref15.current = createUniverseOnFirstPrompt

	local ref16
	if FFlagBuildExperienceRestoreStoppedPrompt then
		ref16 = React.useRef(nil)
	end

	local ref17 = React.useRef({})
	local ref18 = React.useRef(0)
	local composerImages, setComposerImages2 = React.useState({})
	local ref19 = React.useRef({})

	local composerResourceAttachments, setComposerResourceAttachments = React.useState({})

	local ref20 = React.useRef({})
	local ref21 = React.useRef({
		universeId = data.universeId,
		placeId = data.placeId,
	})
	local ref22 = React.useRef(nil)
	local clockBinding = ReactUtils.useClock()

	local chatScroll = useChatScroll(isLibraryChat)

	local callback7 = React.useCallback(function(p: number, p2)
		GetPlaytestLoadingStore().setAgentStatusForPlaceId(p, p2)
	end, {})

	local callback8 = React.useCallback(function(callback)
		local function fn()
			if callback ~= nil then
				return callback()
			end
			return false
		end
		chatScroll.captureDistanceFromBottom()
		if session == nil then
			return
		end
		session.requestOlderHistoryWhile(fn, function()
			return chatScroll.isNearTopRef.current
		end)
	end, { session, chatScroll })

	local callback9 = React.useCallback(function(callback)
		task.delay(0.1, function()
			if callback() then
				return
			end
			if session == nil then
				return
			end
			if session.getNextHistoryPageToken() == nil then
				return
			end
			if not chatScroll.isNearTopRef.current then
				return
			end

			callback8(callback)
		end)
	end, { callback8, chatScroll, session })

	local current3 = React.useCallback(function(callback)
		if session == nil then
			return
		end
		if session.getNextHistoryPageToken() == nil then
			return
		end
		callback9(callback)
	end, { callback9, session })
	local ref23 = React.useRef(current3)
	ref23.current = current3

	React.useEffect(function()
		chatScroll.setOnScrolledToTop(function()
			callback8(nil)
		end)
		return function()
			chatScroll.setOnScrolledToTop(nil)
		end
	end, { chatScroll.setOnScrolledToTop, callback8 })

	React.useEffect(
		function()
			if not hydrateHistoryWhen or session == nil then
				if setState4 ~= nil then
					setState4({
						session = session,
						sessionId = sessionId,
						universeId = universeId,
						hydrateHistoryWhen = hydrateHistoryWhen,
						isLoading = false,
					})
				end
				return
			end

			local flag = false
			local function setHistoryLoading(isLoading: boolean) -- 7 equivalent calls inferred from this helper
				if setState4 == nil or flag then
					return
				end
				setState4({
					session = session,
					sessionId = sessionId,
					universeId = universeId,
					hydrateHistoryWhen = hydrateHistoryWhen,
					isLoading = isLoading,
				})
			end
			setHistoryLoading(not (session.hasLoadedHistory() and #session.getMergedHistory(false) > 0)) -- inferred equivalent call

			local currentSessionId = sessionId
			local function isHydrateCancelled(): boolean -- 5 equivalent calls inferred from this helper
				if flag then
					return true
				end
				if currentSessionId ~= nil and currentSessionId ~= "" then
					return session.getCasSessionId() ~= currentSessionId
				end
				return false
			end
			local function continueAfterSessionReady() -- 2 equivalent calls inferred from this helper
				if isHydrateCancelled() then -- inferred equivalent call
					return
				end
				ref23.current(isHydrateCancelled)
			end

			local function hydrateKnownSession(casSessionId: string)
				session.setCasSessionId(casSessionId)

				if isLibraryChat and ref3.current ~= nil then
					setHistoryLoading(false) -- inferred equivalent call
					return
				end

				if
					not isLibraryChat
					and session.hasLoadedHistory()
					and #session.getMergedHistory(false) > 0
					and (not FFlagBuildExperienceModelPicker or session.hasObservedModels(false))
				then
					continueAfterSessionReady() -- inferred equivalent call
					setHistoryLoading(false) -- inferred equivalent call
				else
					local result = session.refreshSession(isHydrateCancelled, true)
					if result and not isHydrateCancelled() then -- inferred equivalent call
						continueAfterSessionReady() -- inferred equivalent call
					end
					setHistoryLoading(false) -- inferred equivalent call
				end
			end

			task.spawn(function()
				local currentSessionId = sessionId
				if isLibraryChat and (currentSessionId == nil or currentSessionId == "") then
					currentSessionId = session.getCasSessionId()
				end
				if currentSessionId ~= nil and currentSessionId ~= "" then
					hydrateKnownSession(currentSessionId)
					return
				end
				if FFlagBuildExperienceModelPicker then
					local casSessionId = session.getCasSessionId()
					if
						casSessionId ~= nil
						and session.hasLoadedHistory()
						and #session.getMergedHistory(false) > 0
						and not session.hasObservedModels(false)
					then
						hydrateKnownSession(casSessionId)
						return
					end
				end

				if
					universeId == nil
					or universeId == 0
					or session.hasLoadedHistory() and #session.getMergedHistory(false) > 0
				then
					setHistoryLoading(false) -- inferred equivalent call

					return
				end

				local sessionFindByUniverse = creatorAgentChatStore.sessionFindByUniverse({
					universeId = universeId,
					sort = "desc",
					application = "build",
					filterByPinForBuild = true,
				})
				while sessionFindByUniverse.state(false).status == "pending" and not isHydrateCancelled() do -- inferred equivalent call
					task.wait()
				end
				if isLibraryChat then
					if isHydrateCancelled() then -- inferred equivalent call
						return
					end
					local casSessionId = session.getCasSessionId()
					if casSessionId ~= nil and casSessionId ~= "" then
						hydrateKnownSession(casSessionId)
						return
					end
				end

				if isHydrateCancelled() or sessionFindByUniverse.state(false).status ~= "succeeded" then -- inferred equivalent call
					setHistoryLoading(false) -- inferred equivalent call
					return
				end

				local result = sessionFindByUniverse.state(false).result
				local sessions = if result ~= nil then result.sessions else nil
				local session2 = if typeof(sessions) == "table" then sessions[1] else nil
				local sessionId2 = if typeof(session2) == "table" then session2.sessionId else nil
				if typeof(sessionId2) ~= "string" or sessionId2 == "" then
					session.markHistoryLoaded()
					setHistoryLoading(false) -- inferred equivalent call
					return
				end

				setState2({
					universeId = universeId,
					placeId = placeId,
					sessionId = sessionId2,
					accountId = if FFlagBuildExperienceModelPicker then accountId else nil,
				})
			end)

			return function()
				flag = true
			end
		end,
		{
			session,
			sessionId,
			universeId,
			placeId,
			creatorAgentChatStore,
			hydrateHistoryWhen,
			isLibraryChat,
			accountId,
		}
	)

	React.useEffect(function()
		if session == nil then
			return
		end
		local flag = false
		local function refreshKnownSession()
			local casSessionId = session.getCasSessionId()
			if (casSessionId == nil or casSessionId == "") and sessionId ~= nil and sessionId ~= "" then
				casSessionId = sessionId
			end
			if casSessionId == nil or casSessionId == "" then
				return
			end
			task.spawn(function()
				local function isRefreshCancelled()
					return flag
				end
				local result = session.refreshSession(isRefreshCancelled, true)
				if result and not flag then
					ref23.current(function()
						return flag
					end)
				end
			end)
		end

		local connection = MessageBusService:Subscribe(
			messageId,
			function(_)
				ref.current = true
				if buildAppStorageKey then
					local casSessionId = session.getCasSessionId()
					if (casSessionId == nil or casSessionId == "") and sessionId ~= nil and sessionId ~= "" then
						casSessionId = sessionId
					end

					local v = FFlagBuildExperiencePrefillSkipsDraftPersist
						and ref9.current ~= ""
						and ref9.current == ref11.current
					if casSessionId ~= nil and casSessionId ~= "" and not v then
						local chatDraft = BuildAppStorage.getChatDraft(casSessionId) or ""

						local current
						if FFlagBuildChatLimitAndroidComposerText then
							current = limitComposerText(chatDraft)
						else
							current = chatDraft
						end

						ref10.current = current
						ref9.current = current
						setComposerText(current)
						if FFlagBuildExperiencePromptQueue then
							fn2(trimMessage(current) ~= "") -- inferred equivalent call
						end

						if FFlagBuildExperienceInGameShellComposer and v11 ~= nil and v11.current ~= nil then
							v11.current(current)
						end
						callback5(nil)
					end
				end
				refreshKnownSession()
			end,
			false,
			true
		)
		local onUnhideConnection = AppLifecycleObserverService.OnUnhide:Connect(refreshKnownSession)

		return function()
			flag = true
			connection:Disconnect()
			onUnhideConnection:Disconnect()
		end
	end, { session, sessionId, ref, v11 })

	React.useEffect(function()
		if not hydrateHistoryWhen then
			return
		end
		chatScroll.lockToBottom()
	end, { hydrateHistoryWhen, isLibraryChat, session, sessionId, chatScroll })

	local callback10 = React.useCallback(function(current: string)
		ref9.current = current
		setComposerText(current)
		if FFlagBuildExperiencePromptQueue then
			fn2(trimMessage(current) ~= "") -- inferred equivalent call
		end

		if FFlagBuildExperienceInGameShellComposer and v11 ~= nil and v11.current ~= nil then
			v11.current(current)
		end
		callback5(nil)
	end, { setComposerText, fn2, callback5 })

	local fn3 = if buildAppStorageKey
		then React.useCallback(function()
			if ref12.current ~= nil then
				task.cancel(ref12.current)
				ref12.current = nil
			end
		end, {})
		else nil

	local fn4 = if FFlagBuildExperienceNewGameChatDraft
		then React.useCallback(function()
			local current = ref13.current
			if current ~= nil and current ~= "" then
				return current
			end

			if ref15.current then
				return getNewGameChatDraftKey()
			end

			return nil
		end, {})
		else nil

	local fn5 = if buildAppStorageKey
		then React.useCallback(function(current: string)
			ref10.current = current
			fn3()

			local v = if FFlagBuildExperienceNewGameChatDraft then fn4() else ref13.current
			if v == nil or v == "" then
				return
			end

			ref12.current = task.delay(0.5, function()
				ref12.current = nil
				BuildAppStorage.setChatDraft(v, current)
			end)
		end, { fn3, fn4 })
		else nil

	local fn6 = if buildAppStorageKey
		then React.useCallback(function(current: string)
			local v = if FFlagBuildExperienceNewGameChatDraft then fn4() else ref13.current
			if v == nil or v == "" then
				return
			end

			ref10.current = current
			fn3()
			BuildAppStorage.setChatDraft(v, current)
		end, { fn3, fn4 })
		else nil

	local fn7 = if buildAppStorageKey and FFlagBuildExperiencePromptQueue
		then React.useCallback(function(p: string)
			fn6(p)
			if FFlagBuildExperienceNewGameChatDraft and ref15.current then
				local newGameChatDraftKey = getNewGameChatDraftKey()
				if newGameChatDraftKey ~= nil then
					BuildAppStorage.setChatDraft(newGameChatDraftKey, p)
				end
			end
		end, { fn6 })
		else nil

	local fn8 = if buildAppStorageKey and FFlagBuildExperiencePromptQueue
		then React.useCallback(function(p: string, p2)
			local kind = p2.getCasSessionId()
			if (kind == nil or kind == "") and FFlagBuildExperienceNewGameChatDraft then
				kind = getNewGameChatDraftKey()
			end
			if kind == nil or kind == "" then
				return
			end
			local chatDraft = BuildAppStorage.getChatDraft(kind)
			if chatDraft == nil or chatDraft == "" then
				BuildAppStorage.setChatDraft(kind, p)
			end
		end, {})
		else nil

	local fn9 = if buildAppStorageKey
		then React.useCallback(function(current: string, kind: string?)
			local newGameChatDraftKey
			if FFlagBuildExperienceNewGameChatDraft and ref15.current then
				newGameChatDraftKey = getNewGameChatDraftKey()
			end

			if newGameChatDraftKey ~= nil then
				BuildAppStorage.setChatDraft(newGameChatDraftKey, "")
			end

			if kind == nil or kind == "" or ref10.current ~= current then
				return
			end
			ref10.current = ""
			fn3()
			BuildAppStorage.setChatDraft(kind, "")
		end, { fn3 })
		else nil

	local setComposerText2 = React.useCallback(function(p: string)
		local v = if FFlagBuildChatLimitAndroidComposerText then limitComposerText(p) else p
		callback10(v)
		if buildAppStorageKey then
			if FFlagBuildExperiencePrefillSkipsDraftPersist then
				local current = ref11.current
				if current ~= nil and v == current then
					return
				end
				ref11.current = nil
			end
			if FFlagBuildExperiencePromptQueue and v == "" then
				fn6(v)
			else
				fn5(v)
			end
		end
	end, { callback10, fn5, fn6 })

	local setPrefilledComposerText = if FFlagBuildExperiencePrefillSkipsDraftPersist and buildAppStorageKey
		then React.useCallback(function(p: string)
			local current = if FFlagBuildChatLimitAndroidComposerText then limitComposerText(p) else p
			ref11.current = current
			callback10(current)
		end, { callback10 })
		else setComposerText2

	if FFlagBuildExperienceNewGameChatDraft and buildAppStorageKey then
		React.useEffect(function()
			if not flag3 or casSessionId ~= nil and casSessionId ~= "" then
				return
			end

			local newGameChatDraftKey = getNewGameChatDraftKey()
			if newGameChatDraftKey == nil then
				return
			end

			local chatDraft = BuildAppStorage.getChatDraft(newGameChatDraftKey) or ""
			local current = if FFlagBuildChatLimitAndroidComposerText then limitComposerText(chatDraft) else chatDraft
			if current ~= "" and ref9.current == "" then
				ref10.current = current
				callback10(current)
			end
		end, { flag3, casSessionId, callback10 })
	end

	React.useEffect(
		function()
			if not buildAppStorageKey then
				return
			end
			if casSessionId == nil or casSessionId == "" then
				return
			end
			local current = ref14.current
			ref14.current = casSessionId
			fn3()

			if
				FFlagBuildExperiencePrefillSkipsDraftPersist
				and current == nil
				and ref9.current ~= ""
				and ref9.current == ref11.current
			then
				ref10.current = BuildAppStorage.getChatDraft(casSessionId) or ""
			elseif current == nil and ref9.current ~= "" then
				ref10.current = ref9.current
				BuildAppStorage.setChatDraft(casSessionId, ref9.current)
			else
				local chatDraft = BuildAppStorage.getChatDraft(casSessionId) or ""

				local current4
				if FFlagBuildChatLimitAndroidComposerText then
					current4 = limitComposerText(chatDraft)
				else
					current4 = chatDraft
				end

				ref10.current = current4
				callback10(current4)
			end

			return function()
				local hasCurrent = ref12.current ~= nil
				fn3()
				if hasCurrent then
					BuildAppStorage.setChatDraft(casSessionId, ref10.current)
				end
			end
		end,
		{
			casSessionId,
			fn3,
			callback10,
			if FFlagBuildExperienceModelPicker then session else nil,
		}
	)

	local ref24 = if FFlagBuildChatAttachTextFiles then React.useRef({}) else nil

	if FFlagBuildChatAttachTextFiles then
		React.useEffect(function()
			return function()
				for _, instance in ref24.current do
					instance:Destroy()
				end
				table.clear(ref24.current)
			end
		end, {})
	end

	local function cancelRemovedTextFileLoads(current)
		local refCurrent = ref24.current
		if next(refCurrent) == nil then
			return
		end
		local resourceAttachmentUriSet = {}
		for _, item in current do
			resourceAttachmentUriSet[chatTypes.getResourceAttachmentUri(item)] = true
		end
		for k, instance in refCurrent do
			if not resourceAttachmentUriSet[k] then
				refCurrent[k] = nil
				instance:Destroy()
			end
		end
	end

	local chatSessionTelemetryGranularity =
		if FFlagBuildChatAttachmentTelemetry then useChatSessionTelemetryGranularity(session) else nil

	local function commitComposerResourceAttachments(current, flag: boolean?) -- 5 equivalent calls inferred from this helper
		if FFlagBuildChatAttachTextFiles then
			cancelRemovedTextFileLoads(current)
		end
		ref20.current = current
		setComposerResourceAttachments(current)
		if not FFlagBuildChatAttachTextFiles or not flag then
			callback5(nil)
		end
	end

	local function findComposerResourceAttachmentIndexByUri(p: string)
		for k, v in ref20.current do
			if chatTypes.getResourceAttachmentUri(v) == p then
				return k
			end
		end
		return nil
	end

	local function addComposerResourceAttachment(p, p2, flag: boolean?) -- 1 equivalent call inferred from this helper
		local clone = table.clone(ref20.current)
		table.insert(clone, p)
		commitComposerResourceAttachments(clone) -- inferred equivalent call
		if FFlagBuildChatAttachmentTelemetry and flag ~= true then
			attachmentTelemetry.get().logResourceAdded(chatSessionTelemetryGranularity(), p, p2)
		end
	end

	local v12 = if FFlagBuildChatPasteAsAttachment then React.useCallback(addComposerResourceAttachment, {}) else nil

	local function addComposerPastedText(value: string, p): boolean
		for _, v in ref20.current do
			if pastedTextAttachment.getPastedText(v) == value then
				return true
			end
		end
		if FFlagBuildChatPasteDetectedTelemetry then
			local result = assert(utf8.len(value), "Pasted text must be valid UTF-8")
			local pasteOutcome = getPasteOutcome(value)
			if result >= FIntBuildChatPasteDetectedMinCharacters then
				attachmentTelemetry.get().logPasteDetected(
					chatSessionTelemetryGranularity(),
					result,
					pasteOutcome,
					getRemainingResourceAttachments(ref20.current) == 0,
					p
				)
			end
			if pasteOutcome ~= "WithinThreshold" then
				return false
			end
		end
		if getRemainingResourceAttachments(ref20.current) == 0 then
			return false
		end
		if FFlagBuildChatAttachmentTelemetry then
			addComposerResourceAttachment(pastedTextAttachment.create(value), p) -- inferred equivalent call
		else
			addComposerResourceAttachment(pastedTextAttachment.create(value))
		end
		return true
	end

	local v13 = if FFlagBuildChatPasteAsAttachment then React.useCallback(addComposerPastedText, {}) else nil

	local function loadComposerTextFile(uri: string, instance)
		local v = if FFlagBuildChatAttachmentTelemetry then nil else nil
		local v14 = if FFlagBuildChatAttachmentTelemetry then nil else nil
		local textFileAsync

		if FFlagBuildChatAttachmentTelemetry then
			local startTime = os.clock()
			textFileAsync, v = readTextFileAsync(instance)
			v14 = os.clock() - startTime
		else
			textFileAsync = readTextFileAsync(instance)
		end

		if ref24.current[uri] ~= instance then
			return
		end
		ref24.current[uri] = nil
		local mimeType = instance:GetMimeType()
		instance:Destroy()

		local clone = table.clone(ref20.current)
		for k, v15 in clone do
			if v15.type == "resource" and v15.resource.uri == uri then
				clone[k] = pickedTextFileAttachment.settle(v15, textFileAsync, mimeType)
				commitComposerResourceAttachments(clone, true) -- inferred equivalent call
				if FFlagBuildChatAttachmentTelemetry then
					attachmentTelemetry.get().logTextFileSettled(chatSessionTelemetryGranularity(), clone[k], v, v14)
				end
				return
			end
		end
	end

	local function addComposerPickedTextFiles(files, p)
		local clone = table.clone(ref20.current)
		local remainingResourceAttachments = getRemainingResourceAttachments(clone)
		local uris = {}
		local list = if FFlagBuildChatAttachmentTelemetry then {} else nil
		for i, file in files do
			if i > remainingResourceAttachments then
				file:Destroy()
			else
				local loading = pickedTextFileAttachment.createLoading(file:GetName())
				ref24.current[loading.resource.uri] = file
				table.insert(clone, loading)
				table.insert(uris, loading.resource.uri)
				if FFlagBuildChatAttachmentTelemetry then
					table.insert(list, { attachment = loading, file = file })
				end
			end
		end
		if #uris == 0 then
			return
		end
		commitComposerResourceAttachments(clone) -- inferred equivalent call
		if FFlagBuildChatAttachmentTelemetry then
			local result = chatSessionTelemetryGranularity()
			for _, item in list do
				attachmentTelemetry.get().logResourceAdded(result, item.attachment, p, item.file)
			end
		end
		for _, v in uris do
			task.spawn(loadComposerTextFile, v, ref24.current[v])
		end
	end

	local v14 = if FFlagBuildChatAttachTextFiles then React.useCallback(addComposerPickedTextFiles, {}) else nil

	local function removeComposerResourceAttachmentAtIndex(index: number)
		local clone = table.clone(ref20.current)
		table.remove(clone, index)
		commitComposerResourceAttachments(clone) -- inferred equivalent call
	end

	local function clearComposerResourceAttachments()
		commitComposerResourceAttachments({}) -- inferred equivalent call
	end
	local ref25 = React.useRef(commitComposerResourceAttachments)
	ref25.current = commitComposerResourceAttachments
	React.useLayoutEffect(function()
		local current = ref21.current
		if current.universeId ~= data.universeId or current.placeId ~= data.placeId then
			ref25.current({})
		end
		ref21.current = {
			universeId = data.universeId,
			placeId = data.placeId,
		}
	end, { data.universeId, data.placeId })

	local ref26 = if FFlagBuildChatAttachPhotos then React.useRef({}) else nil

	local ref27 = if FFlagBuildChatAttachPhotos then React.useRef(session) else nil
	if FFlagBuildChatAttachPhotos then
		ref27.current = session
	end
	if FFlagBuildChatAttachPhotos then
		React.useEffect(function()
			return function()
				for _, v in ref26.current do
					v.cancel()
				end
				table.clear(ref26.current)
			end
		end, {})
	end

	local function cancelRemovedPickedImageUploads(current)
		local refCurrent = ref26.current
		if next(refCurrent) == nil then
			return
		end
		local idSet = {}
		for _, item in current do
			if item.id ~= nil then
				idSet[item.id] = true
			end
		end
		for k, v in refCurrent do
			if not idSet[k] then
				refCurrent[k] = nil
				v.cancel()
			end
		end
	end

	local function commitComposerImages(current) -- 4 equivalent calls inferred from this helper
		if FFlagBuildChatAttachPhotos then
			cancelRemovedPickedImageUploads(current)
		end
		ref19.current = current
		setComposerImages2(current)
	end

	local function hasFailedComposerImage(items): boolean -- 4 equivalent calls inferred from this helper
		for _, item in items do
			if (not FFlagBuildChatAttachPhotos or item.id == nil) and item.uploadStatus == "failed" then
				return true
			end
		end
		return false
	end

	local function updateComposerImage(capture, callback)
		local current = ref19.current
		local clone = table.clone(current)
		for k, v in current do
			if v.capture == capture then
				clone[k] = callback(v)
				commitComposerImages(clone) -- inferred equivalent call
				return clone
			end
		end
		return current
	end

	local function updateComposerPickedImage(id: string, callback)
		local clone = table.clone(ref19.current)
		for k, v in clone do
			if v.id == id then
				clone[k] = callback(v)
				commitComposerImages(clone) -- inferred equivalent call
				break
			end
		end
	end

	local function reportPickedImageUpload(p, durations)
		local current = ref27.current
		reportPickedImageUploadFinished({
			universeId = if current ~= nil then current.universeId else nil,
			placeId = if current ~= nil then current.placeId else nil,
			conversationId = if current ~= nil then current.getCasSessionId() else nil,
		}, p, durations)
	end

	local function onPickedImageUploadUpdate(id: string, data)
		if FFlagBuildChatAttachmentTelemetry then
			attachmentTelemetry.get().logPickedImageUpdate(chatSessionTelemetryGranularity(), id, data)
		elseif data.status == "Approved" then
			reportPickedImageUpload("Approved", data.durations)
		elseif data.status == "Failed" then
			reportPickedImageUpload(data.error, data.durations)
		end
		updateComposerPickedImage(id, function(p)
			if data.status == "Loaded" then
				return pickedImageAttachment.withPreview(p, data.content, data.aspectRatio)
			elseif data.status == "Approved" then
				return pickedImageAttachment.approve(p, data.assetId)
			end
			return pickedImageAttachment.fail(p, data.error)
		end)
	end

	local function beginComposerImageUpload(capture)
		ref18.current += 1
		local current = ref18.current
		ref17.current[capture] = current

		local items = updateComposerImage(capture, function(p)
			local clone = table.clone(p)
			clone.uri = nil
			clone.uploadStatus = "uploading"
			clone.uploadError = nil
			return clone
		end)
		if FFlagBuildChatCaptureUploadConsistency or not hasFailedComposerImage(items) then -- inferred equivalent call
			callback5(nil)
		end

		local now = if FFlagBuildChatAttachmentTelemetry then os.clock() else nil
		uploadCaptureAsync(capture)
			:andThen(function(p)
				if ref17.current[capture] ~= current then
					return
				end
				ref17.current[capture] = nil
				local items = updateComposerImage(capture, function(p2)
					local clone = table.clone(p2)
					clone.uri = `rbxassetid://{p.assetId}`
					clone.uploadStatus = "uploaded"
					clone.uploadError = nil
					return clone
				end)
				if FFlagBuildChatAttachmentTelemetry then
					attachmentTelemetry.get().logCaptureUploaded(
						chatSessionTelemetryGranularity(),
						items,
						capture,
						tostring(p.assetId),
						os.clock() - now
					)
				end

				if not FFlagBuildChatCaptureUploadConsistency and not hasFailedComposerImage(items) then -- inferred equivalent call
					callback5(nil)
				end
			end)
			:catch(function(uploadError)
				if ref17.current[capture] ~= current then
					return
				end
				ref17.current[capture] = nil
				if FFlagBuildChatAttachmentTelemetry then
					local result = updateComposerImage(capture, function(p)
						local clone = table.clone(p)
						clone.uri = nil
						clone.uploadStatus = "failed"
						clone.uploadError = uploadError
						return clone
					end)

					attachmentTelemetry.get().logCaptureUploadFailed(
						chatSessionTelemetryGranularity(),
						result,
						capture,
						uploadError,
						os.clock() - now
					)
				else
					updateComposerImage(capture, function(p)
						local clone = table.clone(p)
						clone.uri = nil
						clone.uploadStatus = "failed"
						clone.uploadError = uploadError
						return clone
					end)
				end
				if not FFlagBuildChatCaptureUploadConsistency then
					callback5(formatted2)
				end
			end)
	end

	local function setComposerImages(list, composerImages)
		local current = ref19.current
		local list2 = {}
		local captures = {}
		local list3 = if FFlagBuildChatAttachmentTelemetry then {} else nil

		for i = 1, math.min(#list, chatConstants.MAX_IMAGE_ATTACHMENTS) do
			local item = list[i]
			local v = item

			if FFlagBuildChatCaptureUploadConsistency then
				if item.capture ~= nil then
					local found
					for _, v15 in current do
						if v15.capture == item.capture then
							found = v15
							break
						end
					end
					if found ~= nil then
						v = found
					elseif item.uri == nil and item.uploadStatus ~= nil then
						continue
					end
				end
			elseif item.capture ~= nil and item.uri == nil and item.uploadStatus == nil then
				for _, v15 in current do
					if v15.capture == item.capture then
						v = v15
						break
					end
				end
			end

			if FFlagBuildChatAttachPhotos and item.id ~= nil then
				local found
				for _, v15 in current do
					if v15.id == item.id then
						found = v15
						break
					end
				end
				if found ~= nil then
					v = found
				elseif item.uri == nil then
					continue
				end
			end

			if v.uri ~= nil and v.uploadStatus == nil then
				v = table.clone(v)
				v.uploadStatus = "uploaded"
			elseif v.capture ~= nil and v.uri == nil and v.uploadStatus == nil then
				v = table.clone(v)
				v.uploadStatus = "uploading"
				table.insert(captures, v.capture)
				if FFlagBuildChatAttachmentTelemetry and v.attachmentId == nil then
					v.attachmentId = game:GetService("HttpService"):GenerateGUID(false)
					if composerImages ~= nil then
						table.insert(list3, v)
					end
				end
			end
			table.insert(list2, v)
		end

		for _, v in current do
			local found = false
			for _, item in list2 do
				if item.capture == v.capture then
					found = true
					break
				end
			end
			if not found and v.capture ~= nil then
				ref17.current[v.capture] = nil
			end
		end
		commitComposerImages(list2) -- inferred equivalent call

		if FFlagBuildChatCaptureUploadConsistency or not hasFailedComposerImage(list2) then -- inferred equivalent call
			callback5(nil)
		end
		if FFlagBuildChatAttachmentTelemetry and composerImages ~= nil then
			local result = chatSessionTelemetryGranularity()
			for _, item in list3 do
				attachmentTelemetry.get().logImageAdded(result, item, composerImages)
			end
		end
		for _, capture in captures do
			beginComposerImageUpload(capture)
		end
	end
	local ref28 = React.useRef(setComposerImages)
	ref28.current = setComposerImages

	local function addComposerPickedImages(items, p)
		local photoAttachmentFlow = getPhotoAttachmentFlow()
		if photoAttachmentFlow == nil then
			for _, instance in items do
				instance:Destroy()
			end
			error("addComposerPickedImages needs a photo attachment flow")
		end
		local clone = table.clone(ref19.current)
		local remainingImageAttachments = getRemainingImageAttachments(clone)
		local list = {}

		local list2 = if FFlagBuildChatAttachmentTelemetry then {} else nil

		for i, file in items do
			if i > remainingImageAttachments then
				file:Destroy()
			else
				local loading, id = pickedImageAttachment.createLoading()
				table.insert(clone, loading)
				table.insert(list, { id = id, file = file })
				if FFlagBuildChatAttachmentTelemetry then
					table.insert(list2, { image = loading, file = file })
				end
			end
		end
		if #list == 0 then
			return
		end
		commitComposerImages(clone) -- inferred equivalent call
		if FFlagBuildChatAttachmentTelemetry then
			local result = chatSessionTelemetryGranularity()
			for _, item in list2 do
				attachmentTelemetry.get().logImageAdded(result, item.image, p, item.file)
			end
		end
		if FFlagBuildChatCaptureUploadConsistency or not hasFailedComposerImage(clone) then -- inferred equivalent call
			callback5(nil)
		end
		for _, item in list do
			local id = item.id
			ref26.current[id] = startPickedImageUpload(item.file, photoAttachmentFlow, function(data)
				onPickedImageUploadUpdate(id, data)
			end)
			if FFlagBuildChatAttachmentTelemetry then
				attachmentTelemetry.get().watchPickedImageUpload(id, ref26.current[id].getStep)
			end
		end
	end

	local v15 = if FFlagBuildChatAttachPhotos then React.useCallback(addComposerPickedImages, {}) else nil

	local function retryComposerPickedImage(id: string, p)
		local entry = ref26.current[id]
		if entry == nil or not pickedImageAttachment.canRetry(p) then
			return
		end
		if FFlagBuildChatAttachmentTelemetry then
			attachmentTelemetry.get().logRetryClick(
				chatSessionTelemetryGranularity(),
				getAttachmentEventParameters.forImage(p)
			)
		end
		updateComposerPickedImage(id, pickedImageAttachment.retry)
		entry.retry()
	end

	local function retryComposerImage(key: number)
		local entry = ref19.current[key]
		if FFlagBuildChatAttachPhotos and entry ~= nil and entry.id ~= nil then
			retryComposerPickedImage(entry.id, entry)
			return
		end
		if entry == nil or entry.capture == nil or entry.uploadStatus ~= "failed" then
			return
		end
		if FFlagBuildChatAttachmentTelemetry then
			attachmentTelemetry.get().logRetryClick(
				chatSessionTelemetryGranularity(),
				getAttachmentEventParameters.forImage(entry)
			)
		end
		beginComposerImageUpload(entry.capture)
	end

	local pendingResourceAttachment
	if FFlagBuildChatAttachTextFiles then
		pendingResourceAttachment = chatTypes.hasPendingResourceAttachment(composerResourceAttachments)
	else
		pendingResourceAttachment = false
	end

	for _, composerImage in composerImages do
		if
			composerImage.uri == nil
			or composerImage.uploadStatus == "uploading"
			or composerImage.uploadStatus == "failed"
		then
			pendingResourceAttachment = true
			break
		end
	end

	local loadError
	local v16
	if FFlagBuildChatAttachTextFiles then
		for _, composerResourceAttachment in composerResourceAttachments do
			if composerResourceAttachment.type == "resource" and composerResourceAttachment.loadError ~= nil then
				loadError = composerResourceAttachment.loadError
			end
		end
	end

	if FFlagBuildChatAttachPhotos then
		for _, composerImage in composerImages do
			if composerImage.loadError ~= nil then
				loadError = composerImage.loadError
				v16 = FIntBuildChatPhotoMaxFileBytes
			elseif
				FFlagBuildChatCaptureUploadConsistency
				and composerImage.capture ~= nil
				and composerImage.uploadStatus == "failed"
			then
				loadError = "UploadFailed"
			end
		end
	end

	local attachmentLoadErrorText
	if FFlagBuildChatAttachTextFiles or FFlagBuildChatAttachPhotos then
		attachmentLoadErrorText = useAttachmentLoadErrorText(loadError, v16)
	end

	local callback11 = React.useCallback(
		function(current: number)
			return function(p: string?, p2: number?)
				if ref5.current ~= current or not sessionOwnerMatches(ref4.current, session, sessionId) then -- inferred equivalent call
					return
				end
				local hasKey = false
				local refCurrent = ref3.current
				if refCurrent ~= nil then
					local getLocalToolActions = refCurrent.getLocalToolActions
					hasKey = next(getLocalToolActions(false).onAnswerSelectedByToolCallId) ~= nil
				end
				if p ~= nil and ref9.current == "" and not hasKey then
					setComposerText2(p)
				end
				local toolResultFailureComposerError = creatorAgentChat.getToolResultFailureComposerError(p2)
				toolResultFailureComposerError = localizationRoact:Format(toolResultFailureComposerError)
				callback5(toolResultFailureComposerError)
			end
		end,
		{
			session,
			sessionId,
			setComposerText2,
			callback5,
			localizationRoact,
		}
	)

	local fundingFailure
	local onPromptFailure = data.onPromptFailure
	if FFlagBuildExperienceModelPicker then
		local state17, setState12 = React.useState(nil)
		fundingFailure = if state17 ~= nil and state17.owner == session then state17 else nil
		onPromptFailure = React.useCallback(function(p: number?, reason)
			if p == CreatorAgentChat.ErrorCodes.OutOfCredits then
				setState12(function(p)
					return { count = if p then p.count + 1 else 1, reason = reason, owner = session }
				end)
			end
			if data.onPromptFailure ~= nil then
				data.onPromptFailure(p, reason)
			end
		end, { session, data.onPromptFailure })
	end

	local callback12 = React.useCallback(
		function(current: number, data2, p: string?, p2, p3, data3)
			if ref5.current ~= current then
				if
					buildAppStorageKey
					and FFlagBuildExperiencePromptQueue
					and data2 ~= nil
					and p ~= nil
					and ref13.current ~= data3.getCasSessionId()
				then
					fn8(p, data3)
				end

				return
			end
			if FFlagBuildExperienceModelPicker and v3 ~= nil and not v3.current then
				GetBuildCreatorCreditRefreshStore(false).settled()

				if buildAppStorageKey and FFlagBuildExperiencePromptQueue and data2 ~= nil and p ~= nil then
					fn8(p, data3)
				end

				return
			end
			callback3(nil)
			ref7.current = nil
			setState5(nil)
			if FFlagBuildExperienceModelPicker then
				GetBuildCreatorCreditRefreshStore(false).settled()
			end

			if data2 ~= nil then
				if onPromptFailure ~= nil then
					onPromptFailure(data2.errorCode, data2.outOfCreditsReason)
				end
				if data3.placeId ~= nil then
					callback7(data3.placeId, "Idle")
				end
				if p2 ~= nil then
					ref28.current(p2)
				end
				if p3 ~= nil then
					ref25.current(p3)
				end

				local current4 = if FFlagBuildExperiencePromptQueue and v4 ~= nil and data2.queueConflictReason == "queue_nonempty" and p ~= nil
					then v4.current
					else nil

				if p ~= nil then
					setComposerText2(p)
					if buildAppStorageKey and FFlagBuildExperiencePromptQueue then
						fn7(p)
					end
					if current4 == nil then
						local promptFailureComposerError = creatorAgentChat.getPromptFailureComposerError(data2)
						promptFailureComposerError = localizationRoact:Format(promptFailureComposerError)
						callback5(promptFailureComposerError)
					end
				end
				if current4 ~= nil then
					task.defer(function()
						current4()
					end)
				end
				task.spawn(function()
					data3.refreshSession(function()
						return ref5.current ~= current
					end)
				end)
				return
			end

			if data3.placeId ~= nil then
				callback7(data3.placeId, "Completed")
			end
			chatScroll.scrollToBottomAfterSend()

			local casSessionId = data3.getCasSessionId()
			if casSessionId ~= nil and casSessionId ~= "" then
				if data.createUniverseOnFirstPrompt and sessionId == nil and data3.universeId ~= nil then
					local v = {
						universeId = data3.universeId,
						placeId = data3.placeId,
						sessionId = casSessionId,
					}
					if FFlagBuildExperienceModelPicker then
						local clone = table.clone(v)
						clone.accountId = accountId
						setState(clone)
					else
						setState(v)
					end
					if data.onProjectResolved ~= nil then
						data.onProjectResolved(v)
					end
				end

				task.spawn(function()
					data3.refreshSession(function()
						return ref5.current ~= current
					end)
				end)
			end
		end,
		{
			v3,
			data.createUniverseOnFirstPrompt,
			onPromptFailure,
			data.onProjectResolved,
			sessionId,
			callback7,
			setState,
			accountId,
			chatScroll,
			setComposerText2,
			callback5,
			callback3,
			setState5,
			localizationRoact,
			fn7,
			fn8,
			v4,
		}
	)

	local ref29 = React.useRef(hydrateHistoryWhen)
	React.useEffect(
		function()
			local v = hydrateHistoryWhen and not ref29.current
			ref29.current = hydrateHistoryWhen

			if isLibraryChat then
				return
			end

			if not hydrateHistoryWhen then
				return
			end

			if not v and not isAssistantResponding and state13 == nil then
				return
			end

			chatScroll.scrollToBottomUnconditionally()
			task.defer(chatScroll.scrollToBottomUnconditionally)
			task.delay(0.15, chatScroll.scrollToBottomUnconditionally)
		end,
		{
			hydrateHistoryWhen,
			isLibraryChat,
			isAssistantResponding,
			state13,
			#messages,
			chatScroll,
		}
	)

	React.useEffect(
		function()
			if ref3.current ~= nil and sessionOwnerMatches(ref4.current, session, sessionId) then -- inferred equivalent call
				return
			end

			if state10 ~= nil then
				return
			end
			if session == nil then
				return
			end

			local resumeSessionKey = getResumeSessionKey(session) -- inferred equivalent call
			if resumeSessionKey == nil then
				return
			end

			local function attachResumedTurn(p, current: number?)
				ref5.current += 1
				local refCurrent = ref5.current
				ref7.current = current
				if placeId ~= nil then
					callback7(placeId, "Loading")
				end
				local resumedAssistantTurn = creatorAgentChat.createResumedAssistantTurn(
					session,
					p,
					function(p)
						callback12(refCurrent, p, nil, nil, nil, session)
					end,
					if current ~= nil then current - 1 else nil,
					callback11(refCurrent),
					callback
				)
				callback3(resumedAssistantTurn, session)
				resumedAssistantTurn.start()
				chatScroll.scrollToBottomUnconditionally()
			end

			local turnState = if sessionStream.activeTurnItemIndex ~= nil then sessionStream.activeTurnState else nil
			local turnStartSequenceId = sessionStream.activeTurnStartSequenceId
			local turnSequenceIds = sessionStream.activeTurnSequenceIds
			if FFlagBuildExperienceOpenTurnResume and turnState == nil then
				turnState = sessionStream.openTurnState
				turnStartSequenceId = sessionStream.openTurnStartSequenceId
				turnSequenceIds = sessionStream.openTurnSequenceIds
			end
			if turnState ~= nil and not turnState.isDone then
				if ref7.current == turnStartSequenceId and state13 ~= nil then
					return
				end

				local result = creatorAgentChatStore.resumeTurnFromHistory(resumeSessionKey, turnState, turnSequenceIds)
				if result ~= nil then
					attachResumedTurn(result, turnStartSequenceId)
				end
				return
			end

			ref7.current = nil

			local activeTurnHandle = creatorAgentChatStore.getActiveTurnHandle(resumeSessionKey)
			local state = if activeTurnHandle ~= nil then activeTurnHandle.state(false) else nil
			local flag = activeTurnHandle ~= nil and state ~= nil and not state.isDone
			if not isAssistantResponding and not flag then
				return
			end

			if flag then
				attachResumedTurn(activeTurnHandle, nil)
			end
		end,
		{
			sessionStream,
			session,
			sessionId,
			creatorAgentChatStore,
			isAssistantResponding,
			state13,
			placeId,
			callback7,
			callback12,
			chatScroll,
			callback3,
			state10,
			callback11,
			callback,
		}
	)

	if FFlagBuildExperienceResumeAfterStop then
		React.useEffect(function()
			if state10 ~= nil and cancelledTurnResume.isCancelConfirmed(state10, sessionStream) then
				setState7(nil)
			end
		end, { sessionStream, state10 })
	end

	local callback13 = React.useCallback(
		function(
			session,
			p: string,
			p2,
			images,
			resourceAttachments,
			current4: number,
			afterSequenceId: number?,
			p3: string?,
			callback13,
			onTerminal,
			callback14,
			p4,
			restoreDraft,
			data,
			selection
		)
			if FFlagSendTemplateContextWithPrompt and selection ~= nil then
				ref2.current = { session = session, promptText = p, selection = selection }
			end

			local function startAdmitted(p5)
				setState5({
					text = p,
					images = images,
					resourceAttachments = resourceAttachments,
					afterSequenceId = afterSequenceId,
				})
				local v = callback4
				if buildAppStorageKey and p3 ~= nil then
					local fn = v
					v = function(p: number?)
						if fn ~= nil then
							fn(p)
						end
						fn9(p3, session.getCasSessionId() or sessionId)
					end
				end

				if FFlagBuildExperienceRestoreStoppedPrompt and ref16 ~= nil then
					local fn = v
					local currentRef = ref16
					v = function(p: number?)
						currentRef.current = current4
						if fn ~= nil then
							fn(p)
						end
					end
				end

				if callback13 ~= nil then
					local fn = v
					v = function(p: number?)
						if fn ~= nil then
							fn(p)
						end
						callback13(session.getCasSessionId())
					end
				end
				local fn = if FFlagBuildExperienceLibrary and callback14 ~= nil
					then function()
						if buildAppStorageKey and p3 ~= nil then
							fn9(p3, session.getCasSessionId() or sessionId)
						end
						callback14(session.getCasSessionId())
					end
					else nil

				if FFlagBuildExperiencePromptQueue and data ~= nil and data.onReceived ~= nil then
					local fn10 = v
					local onReceived = data.onReceived
					v = function(p: number?)
						if fn10 ~= nil then
							fn10(p)
						end
						onReceived(p)
					end
				end
				if FFlagBuildExperienceModelPicker and p4 ~= nil then
					local v17 = p4
					local fn10 = v
					if fn10 ~= nil then
						v = function(p: number?)
							if v17.isCurrent() then
								fn10(p)
							end
						end
					end
					local fn11 = fn
					if fn11 ~= nil then
						fn = function()
							if v17.isCurrent() then
								fn11()
							end
						end
					end
				end
				local v17

				if FFlagBuildExperiencePromptQueue and data ~= nil then
					v17 = {
						onCompleted = data.onCompleted,
						queueClaimId = if FFlagBuildExperiencePromptQueue then data.queueClaimId else nil,
					}
				else
					v17 = nil
				end
				if FFlagBuildExperiencePromptQueue and current then
					local v18 = v17 or {}
					v18.queueMarker = true
					v17 = v18
				end
				local liveAssistantTurn
				liveAssistantTurn = creatorAgentChat.createLiveAssistantTurn(
					session,
					p2,
					function(p)
						if FFlagBuildExperienceModelPicker and p4 ~= nil then
							local current = p4.isCurrent()
							p4.release()
							if not current then
								if ref3.current == liveAssistantTurn and ref5.current == current4 then
									callback3(nil)
									ref7.current = nil
									setState5(nil)
									if session.placeId ~= nil then
										callback7(session.placeId, "Idle")
									end
								end
								if onTerminal ~= nil then
									onTerminal()
								end
								return
							end
						end

						callback12(
							current4,
							p,
							p3,
							if FFlagBuildExperiencePromptQueue and p3 == nil then nil else images,
							if FFlagBuildExperiencePromptQueue and p3 == nil then nil else resourceAttachments,
							session
						)
						if onTerminal ~= nil then
							onTerminal()
						end
					end,
					callback11(current4),
					callback,
					v,
					fn,
					if FFlagBuildExperienceModelPicker then p5 else nil,
					if FFlagBuildExperienceModelPicker and p5 ~= nil then p5.sessionId else nil,
					if FFlagBuildExperienceModelPicker and p4 ~= nil then function(): boolean
						return not p4.isCurrent()
					end else nil,
					selection,
					v17,
					if FFlagBuildChatPromptAttachmentTelemetry then {
						images = images,
						resourceAttachments = resourceAttachments,
					} else nil
				)

				if session.placeId ~= nil then
					callback7(session.placeId, "Loading")
				end
				callback3(liveAssistantTurn, session)
				chatScroll.scrollToBottomAfterSend()
				liveAssistantTurn.start()
			end
			if not FFlagBuildExperienceModelPicker then
				startAdmitted(nil)
				return
			end
			local currentRef = ref6
			local currentSetState = setState9

			p4 = p4 or beginBuildModelSend(
				if buildModelSession ~= nil then buildModelSession.entry else nil,
				CreatorCredit.getCreatorCreditStore(false),
				CreatorAgentChat.experimentOverride.getPromptExperiment(
					CreatorAgentChat.experimentOverride.getKey(session.getCasSessionId()) or pendingExperimentKey
				),
				if enabled and pendingExperimentKey ~= nil then CreatorAgentChat.experimentOverride.getInternalSelection(
					CreatorAgentChat.experimentOverride.getKey(session.getCasSessionId()) or pendingExperimentKey,
					false
				) else nil
			)

			if p4 == nil then
				if onTerminal ~= nil then
					onTerminal()
				end
				return
			end
			local attempt = p4

			local current5 = {
				attempt = attempt,
				started = false,
				onTerminal = onTerminal,
				restoreDraft = restoreDraft,
			}
			currentRef.current = current5
			currentSetState(true)
			local startTime = os.clock()

			local chatOpenId = if FFlagBuildExperiencePaywallBlockTelemetry and FFlagBuildExperienceChatOpenId
				then CreatorAgentChat.chatOpenTelemetry.getChatOpenIdForUniverse(session.universeId)
				else nil

			task.spawn(function()
				local success, result, v = pcall(attempt.prepare, session)
				local flag = not attempt.isCurrent() or ref5.current ~= current4
				if flag or not success or result == nil then
					attempt.release()
					if currentRef.current == current5 then
						currentRef.current = nil
						currentSetState(false)
						setState5(nil)
					end
					if not flag then
						local v17 = LocalizationStrings.CHAT_DEFAULT_FAILURE
						if success and v ~= nil then
							if v.kind == "setup" then
								v17 = creatorAgentChat.getPromptFailureComposerError({
									errorCode = v.errorCode,
									isContentPolicy = false,
									setupStage = if v.setupError and v.setupError.stage ~= "session_load"
										then v.setupError.stage
										else nil,
								})
							elseif v.kind == "unavailable" then
								v17 = LocalizationStrings.MODEL_PICKER_UNAVAILABLE
							elseif v.kind == "denied" then
								v17 = LocalizationStrings.CHAT_ERROR_OUT_OF_CREDITS
								GetBuildCreatorCreditRefreshStore(false).refresh()
							end
							if onPromptFailure ~= nil then
								onPromptFailure(v.errorCode, v.reason)
							end
						end
						if FFlagBuildExperiencePaywallBlockTelemetry then
							local v18 = {
								universeId = session.universeId,
								placeId = session.placeId,
								conversationId = session.getCasSessionId(),
								chatOpenId = chatOpenId,
							}

							local promptStartParameters

							if FFlagBuildChatPromptAttachmentTelemetry then
								promptStartParameters = getPromptStartParameters({
									images = images,
									resourceAttachments = resourceAttachments,
								}, false)
							elseif FFlagBuildExperiencePromptIsInExperienceTelemetry then
								promptStartParameters = {
									isInExperience = game.GameId == 0 and "false" or "true",
								}
							else
								promptStartParameters = nil
							end

							sendBuildExperienceEvent(
								"SEND_PROMPT_START",
								v18,
								promptStartParameters
							)

							local admissionFailureTelemetryParameters = creatorAgentChat.getAdmissionFailureTelemetryParameters(
								if success then v else nil,
								v17,
								math.round((os.clock() - startTime) * 1000)
							)
							if FFlagBuildExperiencePromptIsInExperienceTelemetry then
								admissionFailureTelemetryParameters.isInExperience = game.GameId == 0 and "false"
									or "true"
							end
							sendBuildExperienceEvent("SEND_PROMPT_FAILED", v18, admissionFailureTelemetryParameters)
						end
						if restoreDraft ~= nil then
							restoreDraft(false)
						end
						callback6(localizationRoact:Format(v17))
					elseif ref5.current == current4 and restoreDraft ~= nil then
						restoreDraft(true)
					end
					if onTerminal ~= nil then
						onTerminal(
							not flag and success and v ~= nil and v.kind == "denied" and "denied" or nil
						)
					end
					return
				end
				currentSetState(false)
				current5.started = true
				startAdmitted(result)
			end)
		end,
		{
			buildModelSession,
			pendingExperimentKey,
			ref6,
			result,
			setState9,
			callback6,
			localizationRoact,
			onPromptFailure,
			callback12,
			callback7,
			chatScroll,
			callback3,
			setState5,
			callback11,
			callback,
			callback4,
			fn9,
			sessionId,
			if FFlagSendTemplateContextWithPrompt then ref2 else nil,
		}
	)

	local ref30 = React.useRef(sessionStream.latestSequenceId)
	ref30.current = sessionStream.latestSequenceId
	local startRollbackTurn = React.useCallback(
		function(data, callback, callback14)
			if session == nil then
				callback14()
				return
			end
			if FFlagBuildExperienceModelPicker then
				local current = ref6.current
				if current ~= nil and not current.started and current.attempt.isCurrent() then
					callback14()
					return
				end
			end
			chatScroll.captureStickToBottomForSend()
			ref5.current += 1
			local current = ref5.current
			setState7(nil)
			local agentRollbackPrompt = buildAgentRollbackPrompt(
				data.versionNumber,
				data.noteTitle,
				data.noteDescription
			)
			callback13(
				session,
				agentRollbackPrompt,
				agentRollbackPrompt,
				nil,
				nil,
				current,
				ref30.current,
				nil,
				function()
					chatScroll.scrollToBottomUnconditionally()
					callback()
				end,
				callback14
			)
		end,
		{
			session,
			ref6,
			chatScroll,
			setState7,
			callback13,
		}
	)

	local agentRollbackRequest = useAgentRollbackRequest({
		universeId = universeId,
		placeId = placeId,
		session = session,
		activeTurnHandleRef = ref3,
		startRollbackTurn = startRollbackTurn,
	})

	React.useLayoutEffect(
		function()
			if state11 == nil or sessionOwnerMatches(ref4.current, session, sessionId) then -- inferred equivalent call
				return
			end
			local current = ref4.current
			ref5.current += 1
			ref7.current = nil
			local result = agentRollbackRequest.stopRequestBeforeReceipt(state11)
			if result then
				if current ~= nil and current.session.placeId ~= nil then
					callback7(current.session.placeId, "Idle")
				end
			else
				state11.detach()
				if FFlagBuildExperienceModelPicker then
					local currentRef = ref6
					local current4 = currentRef.current
					if current4 ~= nil and current4.started then
						current4.attempt.unlockSelection()
						currentRef.current = nil
					end
				end
			end
			callback3(nil, nil)
			setState5(nil)
			setState7(nil)
		end,
		{
			session,
			sessionId,
			state11,
			callback3,
			agentRollbackRequest,
			callback7,
			ref6,
		}
	)

	local callback14 = React.useCallback(
		function(
			text: string,
			p,
			images,
			resourceAttachments,
			current: number,
			afterSequenceId: number?,
			p2,
			callback,
			p3
		)
			setState5({
				text = text,
				images = images,
				resourceAttachments = resourceAttachments,
				afterSequenceId = afterSequenceId,
			})
			local retainDraftForCreation
			local universeId
			if FFlagBuildExperienceModelPicker and data.modelSelectionDraftId ~= nil then
				retainDraftForCreation = GetBuildModelSelectionStore(false).retainDraftForCreation(data.modelSelectionDraftId)
			end
			local currentSetState = setState3
			local v = result
			local entry = if buildModelSession ~= nil then buildModelSession.entry else nil
			local function canConfigure(): boolean -- 3 equivalent calls inferred from this helper
				return entry ~= nil and entry.getSelection(false) ~= nil
			end
			if v ~= nil then
				v.pending = true
				currentSetState(true)
			end
			local startTime = os.clock()
			local v17

			local chatOpenId = if FFlagBuildExperienceChatOpenId
				then CreatorAgentChat.chatOpenTelemetry.getChatOpenIdForUniverse(nil)
				else nil

			local result4 = UniverseCreate.getUniverseCreateStore().createUniverse({
				templatePlaceId = getDefaultTemplatePlaceId(),
				isPublish = true,
			}):andThen(function(p4)
				if FFlagBuildExperienceModelPicker then
					universeId = p4.universeId
				end
				Debug.log("info", "build_experience create_universe succeeded", {
					durationMs = math.floor((os.clock() - startTime) * 1000 + 0.5),
					universeId = p4.universeId,
					rootPlaceId = p4.rootPlaceId,
				})
				if FFlagBuildExperiencePromptFailureTelemetry then
					v17 = {
						universeId = p4.universeId,
						placeId = p4.rootPlaceId,
					}
				end

				if if FFlagBuildExperienceModelPicker then not canConfigure() else ref5.current ~= current then -- inferred equivalent call
					return nil
				end

				local universeConfigurationStore = UniverseConfiguration.getUniverseConfigurationStore()

				return universeConfigurationStore.patchConfiguration(p4.universeId, {
					audiences = { 1 },
				}):andThen(function()
					if FFlagBuildExperienceModelPicker and not canConfigure() then -- inferred equivalent call
						return nil
					end
					return universeConfigurationStore.setTeamCreate(p4.universeId, true)
				end)
					:andThen(function()
						if if FFlagBuildExperienceModelPicker then not canConfigure() or v == nil or not v.mounted else ref5.current ~= current then -- inferred equivalent call
							return nil
						end

						local v18 = {
							universeId = p4.universeId,
							placeId = p4.rootPlaceId,
						}
						if FFlagBuildExperienceModelPicker then
							local clone = table.clone(v18)
							clone.accountId = accountId
							setState(clone)
						else
							setState(v18)
						end
						if data.onProjectResolved ~= nil then
							data.onProjectResolved(v18)
						end

						if p2 ~= nil and not p2.isCurrent() then
							return nil
						end

						local session = creatorAgentChatStore.getSessionForProject(
							p4.universeId,
							p4.rootPlaceId,
							sessionId
						)

						if
							enabled
							and (
								FFlagBuildExperienceModelPicker
								and CreatorAgentChat.experimentOverride.has(pendingExperimentKey)
								or v5 ~= nil and v5.current
							)
						then
							session.setPendingExperimentKey(pendingExperimentKey)
						end

						callback13(
							session,
							text,
							p,
							images,
							resourceAttachments,
							current,
							afterSequenceId,
							text,
							nil,
							nil,
							nil,
							p2,
							callback,
							nil,
							p3
						)
						return nil
					end)
			end)
				:catch(function(err)
					Debug.log("warn", "build_experience create_or_configure_universe failed", {
						durationMs = math.floor((os.clock() - startTime) * 1000 + 0.5),
						error = err,
					})

					if ref5.current ~= current or p2 ~= nil and not p2.isCurrent() then
						return
					end

					if FFlagBuildExperiencePromptFailureTelemetry then
						local elapsedMs = math.round((os.clock() - startTime) * 1000)
						local v
						if v17 ~= nil then
							v = { universeId = v17.universeId, placeId = v17.placeId }
						else
							v = {}
						end
						if FFlagBuildExperienceChatOpenId then
							v = {
								universeId = v.universeId,
								placeId = v.placeId,
								chatOpenId = chatOpenId,
							}
						end
						local state = {
							isContentPolicy = "false",
							setupStage = v17 ~= nil and "configure_universe" or "create_universe",

							errorCopyKey = LocalizationStrings.CHAT_CREATE_UNIVERSE_ERROR,
							elapsedMs = tostring(elapsedMs),
							receivedResponse = "false",
							stalled = tostring(elapsedMs >= chatConstants.PROMPT_STALL_SECONDS * 1000),
						}

						state.failureKind = RequestFailureKind.Unknown
						if typeof(err) == "table" and typeof(err.responseCode) == "number" then
							state.failureKind = RequestFailureKind.Http
							state.httpStatusCode = tostring(err.responseCode)
						end
						if FFlagBuildExperiencePromptIsInExperienceTelemetry then
							state.isInExperience = game.GameId == 0 and "false" or "true"
						end

						local promptStartParameters

						if FFlagBuildChatPromptAttachmentTelemetry then
							promptStartParameters = getPromptStartParameters(
								{ images = images, resourceAttachments = resourceAttachments },
								false
							)
						elseif FFlagBuildExperiencePromptIsInExperienceTelemetry then
							promptStartParameters = {
								isInExperience = game.GameId == 0 and "false" or "true",
							}
						else
							promptStartParameters = nil
						end

						sendBuildExperienceEvent(
							"SEND_PROMPT_START",
							v,
							promptStartParameters
						)

						sendBuildExperienceEvent("SEND_PROMPT_FAILED", v, state)
					end

					callback3(nil)
					setState5(nil)
					setComposerText2(text)
					if buildAppStorageKey and FFlagBuildExperiencePromptQueue then
						fn7(text)
					end
					if images ~= nil then
						ref28.current(images)
					end
					if resourceAttachments ~= nil then
						ref25.current(resourceAttachments)
					end
					if p2 ~= nil then
						p2.release()

						setState9(false)
					end
					callback5(formatted)
				end)
			if FFlagBuildExperienceModelPicker then
				result4:finally(function()
					if retainDraftForCreation ~= nil then
						retainDraftForCreation(universeId)
					end
					if v ~= nil then
						v.pending = false
						if v.mounted then
							currentSetState(false)
						end
					end
				end)
			end
		end,
		{
			result,
			buildModelSession,
			setState3,
			setState9,
			sessionId,
			creatorAgentChatStore,
			data.onProjectResolved,
			data.modelSelectionDraftId,
			callback3,
			setComposerText2,
			callback5,
			setState,
			accountId,
			setState5,
			callback13,
			formatted,
			pendingExperimentKey,
			v5,
			fn7,
		}
	)

	local sendMessage = React.useCallback(
		function(callback): boolean
			if not v2 then
				return false
			end
			if result ~= nil and result.pending then
				return false
			end
			local current = ref9.current
			local promptText = trimMessage(current) -- inferred equivalent call

			local refCurrent = ref19.current
			local current4 = ref20.current
			if
				promptText == ""
				and #refCurrent == 0
				and not (if FFlagBuildChatAttachTextFiles then chatTypes.hasEmbeddedResourceAttachment(current4) else FFlagBuildChatPasteAsAttachment and pastedTextAttachment.hasPastedText(
					current4
				))
			then
				setComposerText2("")
				return false
			end
			for _, v in refCurrent do
				if v.uri == nil or v.uploadStatus == "uploading" or v.uploadStatus == "failed" then
					return false
				end
			end
			if FFlagBuildChatAttachTextFiles and chatTypes.hasPendingResourceAttachment(current4) then
				return false
			end
			local current5
			if sessionOwnerMatches(ref4.current, session, sessionId) then -- inferred equivalent call
				current5 = ref3.current
			end

			if isAssistantResponding or isLibraryChat and current5 ~= nil then
				if #refCurrent > 0 or #current4 > 0 then
					return false
				end
				if current5 ~= nil and current5.trySubmitComposerText(promptText) then
					setComposerText2("")
					if ref22.current then
						ref22.current.releaseFocus()
					end
					chatScroll.scrollToBottomAfterSend()
					return true
				end
				return false
			end
			local flag = data.createUniverseOnFirstPrompt == true and universeId == nil
			if not flag and session == nil then
				return false
			end
			if placeId ~= nil and agentRollbackRequestStore.getIsPendingForPlaceId(placeId)(false) then
				return false
			end

			local function restoreDraft(flag: boolean)
				if flag and (ref9.current ~= "" or #ref19.current > 0 or #ref20.current > 0) then
					return
				end

				setComposerText2(promptText)
				if buildAppStorageKey and FFlagBuildExperiencePromptQueue then
					fn7(promptText)
				end
				ref28.current(refCurrent)
				ref25.current(current4)
			end
			local attempt
			if FFlagBuildExperienceModelPicker then
				callback5(nil)
				attempt = beginBuildModelSend(
					if buildModelSession ~= nil then buildModelSession.entry else nil,
					CreatorCredit.getCreatorCreditStore(false),
					CreatorAgentChat.experimentOverride.getPromptExperiment(
						CreatorAgentChat.experimentOverride.getKey(
							if session ~= nil then session.getCasSessionId() else nil
						) or pendingExperimentKey
					),
					if enabled and pendingExperimentKey ~= nil then CreatorAgentChat.experimentOverride.getInternalSelection(
						CreatorAgentChat.experimentOverride.getKey(
							if session ~= nil then session.getCasSessionId() else nil
						) or pendingExperimentKey,
						false
					) else nil
				)

				if attempt == nil then
					return false
				end

				ref6.current = { attempt = attempt, started = false, restoreDraft = restoreDraft }

				setState9(true)
			end
			chatScroll.captureStickToBottomForSend()
			ref5.current += 1
			local current6 = ref5.current
			setState7(nil)
			if buildAppStorageKey then
				fn6(FFlagBuildExperiencePromptQueue and "" or promptText)
			end

			local selection
			if FFlagSendTemplateContextWithPrompt and data.ftuxChipSelection ~= nil then
				selection = data.ftuxChipSelection.snapshot(promptText)
				local current7 = ref2.current
				if selection == nil and current7 ~= nil and current7.session == session and #messages == 0 then
					local clone = table.clone(current7.selection)
					clone.typedText = current7.selection.typedText or promptText ~= current7.promptText
					selection = clone
				end
				if selection ~= nil then
					ref2.current = {
						session = session,
						promptText = promptText,
						selection = selection,
					}
				else
					ref2.current = nil
				end
			end
			callback10("")
			ref28.current({})
			ref25.current({})
			if ref22.current then
				ref22.current.releaseFocus()
			end

			local function startPrompt(a, b)
				if flag then
					callback14(
						promptText,
						a,
						b,
						current4,
						current6,
						sessionStream.latestSequenceId,
						attempt,
						if FFlagBuildExperienceModelPicker then restoreDraft else nil,
						selection
					)
				else
					callback13(
						session,
						promptText,
						a,
						b,
						current4,
						current6,
						sessionStream.latestSequenceId,
						promptText,
						nil,
						nil,
						if FFlagBuildExperienceLibrary then callback else nil,
						attempt,
						if FFlagBuildExperienceModelPicker then restoreDraft else nil,
						nil,
						selection
					)
				end
			end

			if #refCurrent == 0 and #current4 == 0 then
				startPrompt(promptText, nil)
				return true
			end

			local promptBlocks, result4 = buildPromptBlocks(promptText, refCurrent, current4)
			fn(result4)
			startPrompt(promptBlocks, result4)
			return true
		end,
		{
			v2,
			result,
			buildModelSession,
			pendingExperimentKey,
			ref6,
			setState9,
			callback5,
			session,
			sessionId,
			universeId,
			placeId,
			isAssistantResponding,
			isLibraryChat,
			chatScroll,
			setComposerText2,
			callback10,
			fn6,
			fn7,
			callback14,
			callback13,
			data.createUniverseOnFirstPrompt,
			data.ftuxChipSelection,
			if FFlagSendTemplateContextWithPrompt then ref2 else nil,
			if FFlagSendTemplateContextWithPrompt then messages else nil,
			setState7,
			sessionStream,
			agentRollbackRequestStore,
		}
	)

	local v17 = state13 ~= nil or signalState4 or FFlagBuildExperienceModelPicker and state12

	local v18 = v
	if FFlagBuildExperiencePromptQueue then
		v18 = React.useRef(nil)
	end
	local promptQueueSender
	if current then
		local refreshHistory = React.useCallback(function(callback)
			local session2 = session
			if session2 == nil then
				return
			end
			task.spawn(function()
				local result = session2.refreshSession(function()
					return false
				end)
				if callback ~= nil then
					callback(result)
				end
			end)
		end, { session })
		local function getQueuedSendBlocker(): string?
			if not v2 then
				return "read_only"
			end
			if session == nil then
				return "no_session"
			end
			if result ~= nil and result.pending then
				return "project_creation"
			end
			if isAssistantResponding then
				return "busy"
			end

			if ref3.current ~= nil and sessionOwnerMatches(ref4.current, session, sessionId) then -- inferred equivalent call
				return "busy"
			end
			if placeId ~= nil and agentRollbackRequestStore.getIsPendingForPlaceId(placeId)(false) then
				return "rollback"
			end
			if FFlagBuildExperienceModelPicker then
				local current = ref6.current
				if current ~= nil and not current.started and current.attempt.isCurrent() then
					return "model_preparing"
				end
			end
			return nil
		end

		local send = React.useCallback(
			function(data)
				local queuedSendBlocker = getQueuedSendBlocker()
				if queuedSendBlocker ~= nil then
					return false, queuedSendBlocker
				end
				local text = data.text

				local list = {}
				if data.images ~= nil then
					for _, image in data.images do
						table.insert(list, {
							capture = image.capture,
							uri = image.uri,
							uploadStatus = "uploaded",
							previewContent = image.previewContent,
							aspectRatio = image.aspectRatio,
						})
					end
				end
				local resourceAttachments = data.resourceAttachments or {}
				local currentText = text
				local result
				local v
				if #list > 0 or #resourceAttachments > 0 then
					currentText, result = buildPromptBlocks(text, list, resourceAttachments)
					fn(result)
					v = resourceAttachments
				end

				local attempt
				if FFlagBuildExperienceModelPicker then
					attempt = beginBuildModelSend(
						if buildModelSession ~= nil then buildModelSession.entry else nil,
						CreatorCredit.getCreatorCreditStore(false),
						CreatorAgentChat.experimentOverride.getPromptExperiment(
							CreatorAgentChat.experimentOverride.getKey(session.getCasSessionId())
								or pendingExperimentKey
						),
						if enabled and pendingExperimentKey ~= nil then CreatorAgentChat.experimentOverride.getInternalSelection(
							CreatorAgentChat.experimentOverride.getKey(session.getCasSessionId())
								or pendingExperimentKey,
							false
						) else nil
					)

					if attempt == nil then
						return false, "model_unavailable"
					end

					ref6.current = { attempt = attempt, started = false }

					setState9(true)
				end
				chatScroll.captureStickToBottomForSend()
				ref5.current += 1
				local current = ref5.current
				setState7(nil)

				local done = false
				local function finish(p, err: string?) -- 2 equivalent calls inferred from this helper
					if done then
						return
					end
					done = true
					data.onFinished(p, err)
				end
				callback13(
					session,
					text,
					currentText,
					result,
					v,
					current,
					sessionStream.latestSequenceId,
					nil,
					nil,
					function(kind: string?)
						finish(nil, kind == "denied" and "denied" or "not_started") -- inferred equivalent call
					end,
					nil,
					attempt,
					nil,
					{
						onReceived = data.onReceived,
						queueClaimId = if data.queueClaim ~= nil then data.queueClaim.claimId else nil,
						onCompleted = function(p, data2)
							local v
							if data2 ~= nil then
								v = data2.setupStage
									or data2.isContentPolicy and "content_policy"
									or nil
									or (if data2.errorCode ~= nil then `rpc_{data2.errorCode}` else nil)
									or "prompt_failed"

								if FFlagBuildExperiencePromptQueue and data.queueClaim ~= nil then
									if data2.setupStage ~= nil then
										v = data2.setupStage
									elseif data2.queueConflictReason ~= nil then
										v = `conflict_{data2.queueConflictReason}`
									elseif data2.errorCode ~= nil and errorCodeSet[data2.errorCode] == true then
										v = `rpc_{data2.errorCode}`
									else
										v = "ambiguous"
									end
								end
							end

							finish(p, v) -- inferred equivalent call
						end,
					}
				)
				return true, nil
			end,
			{
				v2,
				session,
				sessionId,
				result,
				isAssistantResponding,
				placeId,
				agentRollbackRequestStore,
				buildModelSession,
				ref6,
				setState9,
				pendingExperimentKey,
				chatScroll,
				setState7,
				callback13,
				sessionStream,
			}
		)

		local stop = React.useCallback(function()
			local current = v18.current
			if current ~= nil then
				current()
			end
		end, {})

		promptQueueSender = React.useMemo(
			function()
				return {
					casSessionId = casSessionId,
					send = send,
					isAwaitingUser = pendingLocalToolResponse,
					canStop = v17,
					stop = stop,
					refreshHistory = refreshHistory,
				}
			end,
			{
				refreshHistory,
				casSessionId,
				send,
				pendingLocalToolResponse,
				v17,
				stop,
				v2,
				isAssistantResponding,
				result,
			}
		)
	end

	local callback15 = React.useCallback(
		function()
			if FFlagBuildExperienceModelPicker then
				local currentRef = ref6
				local current = currentRef.current
				if current ~= nil and not current.started then
					current.attempt.release()
					currentRef.current = nil

					setState9(false)
					if not current.started then
						ref5.current += 1
						setState5(nil)
						if current.restoreDraft ~= nil then
							current.restoreDraft(true)
						end
						if current.onTerminal ~= nil then
							current.onTerminal()
						end
						return
					end
				end
			end

			local current
			if sessionOwnerMatches(ref4.current, session, sessionId) then -- inferred equivalent call
				current = ref3.current
			end

			if current == nil then
				agentRollbackRequest.cancelRequestBeforeTurnStarts()
				return
			end
			if FFlagBuildExperienceModelPicker then
				if FFlagBuildExperiencePromptFailureTelemetry and current.reportUserStop ~= nil then
					current.reportUserStop()
				end
				current.stop()
				return
			end

			local refCurrent = ref5.current
			ref5.current += 1

			if FFlagBuildExperiencePromptFailureTelemetry and current.reportUserStop ~= nil then
				current.reportUserStop()
			end

			local promptGoneOut = FFlagBuildExperiencePromptQueue
				and current.hasPromptGoneOut ~= nil
				and current.hasPromptGoneOut()
			local result = agentRollbackRequest.stopRequestBeforeReceipt(current)
			if not result then
				current.stop()
			end
			callback3(nil)
			ref7.current = nil

			if
				FFlagBuildExperienceRestoreStoppedPrompt
				and not promptGoneOut
				and ref16 ~= nil
				and ref16.current ~= refCurrent
				and state7 ~= nil
				and ref9.current == ""
				and sessionStream.isAwaitingUserMessageEcho
			then
				setComposerText2(state7.text)

				if state7.images ~= nil and #ref19.current == 0 then
					ref28.current(state7.images)
				end
				if state7.resourceAttachments ~= nil and #ref20.current == 0 then
					ref25.current(state7.resourceAttachments)
				end
			end

			setState5(nil)
			setState7({
				session = session,
				sessionId = session.getCasSessionId(),
				startSequenceId = if FFlagBuildExperienceResumeAfterStop or FFlagBuildExperienceOpenTurnResume
					then sessionStream.activeTurnStartSequenceId or sessionStream.openTurnStartSequenceId
					else sessionStream.activeTurnStartSequenceId,
				baselineSequenceId = if FFlagBuildExperienceResumeAfterStop then sessionStream.latestSequenceId else nil,
			})
			if placeId ~= nil then
				callback7(placeId, "Idle")
			end
		end,
		{
			ref6,
			setState9,
			session,
			sessionId,
			placeId,
			callback7,
			callback3,
			setState5,
			setState7,
			sessionStream,
			agentRollbackRequest,
			if FFlagBuildExperienceRestoreStoppedPrompt then state7 else nil,
			if FFlagBuildExperienceRestoreStoppedPrompt then setComposerText2 else nil,
		}
	)

	if FFlagBuildExperiencePromptQueue then
		v18.current = callback15
	end

	local v19 = data.autoFocusComposer == nil or data.autoFocusComposer
	local v20 = if data.focusComposerWhen == nil then v19 else data.focusComposerWhen
	React.useEffect(function()
		if not v19 or not v20 then
			return function() end
		end
		local flag = false
		scheduleComposerAutoFocus(ref22, function() -- inferred equivalent call
			return flag
		end)
		return function()
			flag = true
		end
	end, { v19, v20 })

	local callback16 = React.useCallback(function(p: string)
		if placeId == nil then
			return
		end
		local fn
		if game.GameId == 0 then
			fn = function()
				ref.current = true
			end
		end
		local result = launchPlaytestWithLoadingState(placeId, p, true, fn)
		if result and fn ~= nil then
			ref.current = false
		end
	end, { placeId, ref })

	local localToolActions = React.useMemo(function()
		local onAnswerSelectedByToolCallId = {}
		for k, fn in signalState2.onAnswerSelectedByToolCallId do
			onAnswerSelectedByToolCallId[k] = function(p, p2, flag: boolean?)
				callback5(nil)
				fn(p, p2, flag)
			end
		end
		local onAnswerConfirmedByToolCallId = {}
		for k, fn in signalState2.onAnswerConfirmedByToolCallId do
			onAnswerConfirmedByToolCallId[k] = function()
				callback5(nil)
				fn()
			end
		end
		local onAnswerBackByToolCallId = {}
		for k, fn in signalState2.onAnswerBackByToolCallId do
			onAnswerBackByToolCallId[k] = function()
				callback5(nil)
				fn()
			end
		end
		return {
			onAnswerSelectedByToolCallId = onAnswerSelectedByToolCallId,
			onAnswerConfirmedByToolCallId = onAnswerConfirmedByToolCallId,
			onAnswerBackByToolCallId = onAnswerBackByToolCallId,
			onPlanAcceptedByToolCallId = signalState2.onPlanAcceptedByToolCallId,
			onDevProductApprovedByToolCallId = signalState2.onDevProductApprovedByToolCallId,
			onDevProductRejectedByToolCallId = signalState2.onDevProductRejectedByToolCallId,
		}
	end, { signalState2, callback5 })
	local activeAnswerForm = React.useMemo(function()
		return getActiveAnswerForm(activeTurnState, optimisticLocalTools, localToolActions)
	end, { activeTurnState, optimisticLocalTools, localToolActions })
	local submitAnswerText = React.useCallback(function(p: string, p2: string, p3: string)
		local current = ref3.current
		if current == nil or not sessionOwnerMatches(ref4.current, session, sessionId) then -- inferred equivalent call
			return false
		end
		callback5(nil)
		return current.trySubmitAnswerText(p, p2, p3)
	end, { session, sessionId, callback5 })

	local selection
	if FFlagSendTemplateContextWithPrompt then
		local refCurrent = ref2.current
		if refCurrent ~= nil and refCurrent.session == session and #messages == 0 then
			selection = refCurrent.selection
		end
	end

	return {
		currentSessionId = casSessionId,
		internalTesting = internalTesting,
		agentSpecVersion = agentSpecVersion,
		setAgentSpecVersion = setAgentSpecVersion,
		messages = messages,
		localToolActions = localToolActions,
		ftuxRetrySelection = selection,
		answerForm = activeAnswerForm,
		submitAnswerText = submitAnswerText,
		composerText = composerText,
		hasComposerText = state14,
		composerErrorText = if FFlagBuildChatAttachTextFiles or FFlagBuildChatAttachPhotos
			then state15 or attachmentLoadErrorText
			else state15,

		fundingFailure = fundingFailure,
		setComposerText = setComposerText2,
		setPrefilledComposerText = setPrefilledComposerText,
		composerImages = composerImages,
		setComposerImages = setComposerImages,
		retryComposerImage = retryComposerImage,
		composerResourceAttachments = composerResourceAttachments,
		findComposerResourceAttachmentIndexByUri = findComposerResourceAttachmentIndexByUri,
		addComposerResourceAttachment = if FFlagBuildChatPasteAsAttachment then v12 else addComposerResourceAttachment,

		addComposerPastedText = if FFlagBuildChatPasteAsAttachment then v13 else nil,
		addComposerPickedTextFiles = if FFlagBuildChatAttachTextFiles then v14 else nil,

		addComposerPickedImages = if FFlagBuildChatAttachPhotos then v15 else nil,
		removeComposerResourceAttachmentAtIndex = removeComposerResourceAttachmentAtIndex,
		clearComposerResourceAttachments = clearComposerResourceAttachments,
		hasPreparedModelSession = if FFlagBuildExperienceModelPicker
			then buildModelSession ~= nil and buildModelSession.hasObservedModels
			else nil,

		modelSessionModels =
			if FFlagBuildExperienceModelPicker and buildModelSession ~= nil then buildModelSession.models else nil,

		isComposerSendBlocked = pendingResourceAttachment
			or FFlagBuildExperienceModelPicker
				and (
					state5
					or state12
					or buildModelSession ~= nil and buildModelSession.isBusy and not isAssistantResponding
					or state15 ~= nil and not state16
				),

		isAssistantResponding = isAssistantResponding,
		canStopAssistantResponse = v17,
		canSendWhileResponding = pendingLocalToolResponse,
		sendMessage = sendMessage,
		stopAssistantResponse = callback15,
		setScrollingFrame = chatScroll.setScrollingFrame,
		anchorScrollToInstance =
			if FFlagBuildExperienceChatAccordionScrollAnchor then chatScroll.anchorToInstance else nil,

		textBoxRef = ref22,
		clockBinding = clockBinding,
		playtestPlaceId = placeId,
		launchPlaytest = if placeId ~= nil then callback16 else nil,
		hasPublishedTurn = includesPublishTool,
		subagentTaskState = subagentTaskState,
		isHistoryHydrationComplete = isHistoryHydrationComplete,
		isHistoryLoading = isHistoryLoading,
		isHistoryExhausted = isHistoryExhausted,
		promptQueueSender = promptQueueSender,
		serverQueueCapability = serverQueueCapability,
		setQueueRefusalHandler = if current then callback2 else nil,
	}
end

return useChatSessionCore