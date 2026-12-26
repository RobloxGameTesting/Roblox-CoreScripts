local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local ModelPickerTypes = require(BuildExperience.Components.ModelPicker.ModelPickerTypes)
local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local FFlagBuildExperienceCompactEmptyState = require(BuildExperience.Flags.FFlagBuildExperienceCompactEmptyState)

local FFlagBuildDisableNewGameComposerAutoFocus = require(BuildExperience.Flags.FFlagBuildDisableNewGameComposerAutoFocus)
local FFlagBuildChatPasteAsAttachment = require(BuildExperience.Flags.FFlagBuildChatPasteAsAttachment)
local FFlagBuildChatAttachTextFiles = require(BuildExperience.Flags.FFlagBuildChatAttachTextFiles)
local FFlagBuildChatAttachPhotos = require(BuildExperience.Flags.FFlagBuildChatAttachPhotos)
local useBuildModelSelection = require(BuildExperience.Chat.useBuildModelSelection)
local GetBuildModelSelectionStore = require(BuildExperience.Stores.GetBuildModelSelectionStore)

local GuiService = game:GetService("GuiService")
local MessageBusService = game:GetService("MessageBusService")
local UserInputService = game:GetService("UserInputService")

local BuildGameCards = require(parent.DataHydration.BuildGameCards)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local UniverseConfiguration = require(parent.DataHydration.UniverseConfiguration)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local useChatPlaytestFooter = require(BuildExperience.Chat.useChatPlaytestFooter)
local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)

local FFlagBuildExperienceDeveloperProductContext = require(BuildExperience.Flags.FFlagBuildExperienceDeveloperProductContext)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local FFlagBuildRequestPromptChipsOnEdit = require(BuildExperience.Flags.FFlagBuildRequestPromptChipsOnEdit)
local FFlagSendTemplateContextWithPrompt = require(BuildExperience.Flags.FFlagSendTemplateContextWithPrompt)
local ftuxChipSelection = require(BuildExperience.Chat.ftuxChipSelection)
local FFlagBuildPublishSheetReturnOnBack = require(BuildExperience.Flags.FFlagBuildPublishSheetReturnOnBack)
local useBuildPromptChipRequests = require(BuildExperience.Chat.useBuildPromptChipRequests)
local FFlagBuildExperienceFTUXLandingCard = require(BuildExperience.Flags.FFlagBuildExperienceFTUXLandingCard)
local useIsNewBuildUser = require(BuildExperience.utils.useIsNewBuildUser)
local useBuildPromptDraft = require(BuildExperience.Chat.useBuildPromptDraft)
local useChatSessionCore = require(BuildExperience.Chat.useChatSessionCore)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local getCreatorCreditUsageImpressionParameters = require(BuildExperience.Telemetry.getCreatorCreditUsageImpressionParameters)
local FFlagBuildExperienceChatOpenId = require(BuildExperience.Flags.FFlagBuildExperienceChatOpenId)
local FFlagBuildExperienceComposerDictation = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictation)
local useDictationTelemetryGranularity = require(BuildExperience.Components.Chat.useDictationTelemetryGranularity)
local FFlagBuildExperienceClickEventIds = require(BuildExperience.Flags.FFlagBuildExperienceClickEventIds)
local GetBuildPromptChipsStore = require(BuildExperience.Stores.GetBuildPromptChipsStore)
local GetBuildOverflowMenuStore = require(BuildExperience.Stores.GetBuildOverflowMenuStore)
local GetCreatorAgentResumeStore = require(BuildExperience.Stores.GetCreatorAgentResumeStore)
local promptChipsStatus = require(BuildExperience.Stores.GetBuildPromptChipsStore.promptChipsStatus)
local BuildChatPageView = require(script.Parent.BuildChatPageView)
local FFlagBuildEnableFTUXChips = require(BuildExperience.Flags.FFlagBuildEnableFTUXChips)
local FFlagBuildExperienceFTUXChipSendGuidance = require(BuildExperience.Flags.FFlagBuildExperienceFTUXChipSendGuidance)

local FFlagBuildExperienceFTUXChipConversationIdTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceFTUXChipConversationIdTelemetry)

local FFlagBuildExperienceFTUXChipExhaustedTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceFTUXChipExhaustedTelemetry)
local FFlagBuildFTUXChipInfiniteScroll = require(BuildExperience.Flags.FFlagBuildFTUXChipInfiniteScroll)
local useCreatorCreditChatUpsellViewModel = require(script.Parent.useCreatorCreditChatUpsellViewModel)
local FFlagBuildExperienceLibrary = require(parent.SharedFlags).FFlagBuildExperienceLibrary
local FFlagBuildExperienceAnalytics = require(parent.SharedFlags).FFlagBuildExperienceAnalytics
local FFlagBuildExperienceUnreadService = require(BuildExperience.Flags.FFlagBuildExperienceUnreadService)

local FFlagBuildExperienceSuggestedContentRating = require(BuildExperience.Flags.FFlagBuildExperienceSuggestedContentRating)

local useSuggestedContentRatingAttention = if FFlagBuildExperienceSuggestedContentRating
	then require(BuildExperience.Components.SuggestedContentRatingCard.useSuggestedContentRatingAttention)
	else nil

local FFlagBuildAdsFundedNotCreatedError = require(parent.SharedFlags).FFlagBuildAdsFundedNotCreatedError
local FFlagBuildAdUpsell = require(BuildExperience.Flags.FFlagBuildAdUpsell)
local FFlagBuildExperienceAdsAndRobuxTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceAdsAndRobuxTelemetry)
local FFlagBuildAgentAdCampaignCard = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignCard)

local useAgentAdCampaignChatViewModel =
	if FFlagBuildAgentAdCampaignCard then require(script.Parent.useAgentAdCampaignChatViewModel) else nil

local FFlagEnableBuildAdPromotion = require(BuildExperience.Flags.FFlagEnableBuildAdPromotion)

local GetAdUpsellEventStore = if FFlagBuildAdUpsell then require(BuildExperience.Stores.GetAdUpsellEventStore) else nil

local GameConfigurationLabels = if FFlagBuildAdUpsell or FFlagEnableBuildAdPromotion
	then require(BuildExperience.utils.GameConfigurationLabels)
	else nil

local useAdUpsellChatViewModel = if FFlagBuildAdUpsell then require(script.Parent.useAdUpsellChatViewModel) else nil

local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local useGamePermissions = require(BuildExperience.useGamePermissions)

local FFlagBuildExperiencePlaytestCardPublishCta = require(BuildExperience.Flags.FFlagBuildExperiencePlaytestCardPublishCta)
local FFlagBuildExperienceManageDevProduct = require(BuildExperience.Flags.FFlagBuildExperienceManageDevProduct)
local FFlagBuildInspirationTab = require(BuildExperience.Flags.FFlagBuildInspirationTab)
local FFlagBuildExperiencePromptQueue = require(BuildExperience.Flags.FFlagBuildExperiencePromptQueue)

local useKeepComposerFocusOnSend = require(BuildExperience.PromptQueue.useKeepComposerFocusOnSend)

local usePromptQueue =
	if FFlagBuildExperiencePromptQueue then require(BuildExperience.PromptQueue.usePromptQueue) else nil

local PromptQueueUiTypes = require(BuildExperience.PromptQueue.PromptQueueUiTypes)
local FFlagBuildChatCardCarousel = require(BuildExperience.Flags.FFlagBuildChatCardCarousel)
local FFlagBuildChatCardCarouselTelemetry = require(BuildExperience.Flags.FFlagBuildChatCardCarouselTelemetry)
local useBuildChatCarouselCards = require(BuildExperience.Components.BuildChatCarousel.useBuildChatCarouselCards)
local buildAppStorageKey = game:GetEngineFeature("BuildAppStorageKey")

local BuildAppStorage = if buildAppStorageKey then require(BuildExperience.Storage.BuildAppStorage) else nil

local default = require(parent.LinkingProtocol).LinkingProtocol.default
local PermissionsProtocol = require(parent.PermissionsProtocol).PermissionsProtocol
local useTokens = Foundation.Hooks.useTokens

local messageId = MessageBusService:GetMessageId("Realtime", "appResume")

local v = {
	groups = {},
	allComplete = false,
}

local list = {
	"1 of 4: What type of game do you want to create",
	"2 of 4: Pick a style",
	"3 of 4: Pick a location",
	"4 of 4: What do players do?",
	"Looks fun! Hit send",
}

local function neverGateSend(): boolean
	return false
end

local v2 = {
	adUpsellCards = {},
	adUpsellCongratsAnchorIndex = nil,
	adUpsellFreePromotionsRemaining = 0,
	isAdUpsellCreatePending = false,
	isAdCampaignSheetOpen = false,
	hasAdCampaignCreateError = false,
	adCampaignCreateErrorKind = nil,
	adCampaignAttemptedOption = nil,
	adCampaignDurationDays = nil,
	adCampaignEstimatedPriceRobux = nil,
	adCampaignOffers = nil,
	adCampaignRunStartTimeMs = nil,
	adCampaignRunEndTimeMs = nil,
	isAdCampaignCreatedToastVisible = false,
	onAdCampaignCreatedToastDismiss = function() end,
	onAdUpsellCreate = function() end,
	onAdUpsellDismiss = function() end,
	onAdUpsellImpression = function() end,
	onAdCampaignSheetClose = function() end,
	onAdCampaignSheetCreate = function() end,
}

local v3 = {
	isSheetOpen = false,
	isCreatePending = false,
	hasCreateError = false,
	createErrorKind = nil,
	campaignOffers = nil,
	runStartTimeMs = nil,
	onOfferSelected = function() end,
	isCreateDisabled = function(): boolean
		return true
	end,
	getCardState = function()
		return nil
	end,
	onSheetClose = function() end,
	onSheetCreate = function() end,
}

local function getKeyboardTop(): number -- 2 equivalent calls inferred from this helper
	if not UserInputService.OnScreenKeyboardVisible then
		return 0
	end
	local guiInset = GuiService:GetGuiInset()
	return math.max(0, UserInputService.OnScreenKeyboardPosition.Y - guiInset.Y)
end

local function useUniverseSummary(universeId: number?)
	local universeConfigurationStore = UniverseConfiguration.getUniverseConfigurationStore()
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if universeId == nil or universeId == 0 then
				return nil
			end
			return universeConfigurationStore.getAndFetchSummary(universeId).data(p)
		end)
	end, { universeConfigurationStore, universeId })

	return SignalsReact.useSignalState(computed)
end

local function fetchCachedUniverseSummary(universeId: number) -- 2 equivalent calls inferred from this helper
	local universeConfigurationStore = UniverseConfiguration.getUniverseConfigurationStore()
	if universeConfigurationStore.getSummary(universeId).data(false) ~= nil then
		universeConfigurationStore.fetchSummary(universeId)
	end
end

local function getResolvedSessionId(messages, sessionId: string?, universeId: number?)
	if sessionId ~= nil and sessionId ~= "" then
		return sessionId
	end
	for i = #messages, 1, -1 do
		local message = messages[i]

		if
			message.kind == "assistant_turn"
			and message.sessionId ~= nil
			and (universeId == nil or message.universeId == universeId)
		then
			return message.sessionId
		end
	end
	return nil
end

local function getHydratedExperienceName(experienceName: string, universeSummary) -- 1 equivalent call inferred from this helper
	local name = if universeSummary ~= nil then universeSummary.name else nil
	if typeof(name) == "string" and name ~= "" then
		return name
	end
	return experienceName
end

local function hasUserMessage(messages): boolean -- 1 equivalent call inferred from this helper
	for _, message in messages do
		if message.kind == "user_message" then
			return true
		end
	end
	return false
end

local function usePromptChipViewModel(chatSessionCore, target, isChatReadOnly: boolean, ftuxChipSelection)
	local promptChips = {}
	local isPromptChipsLoading = false
	local function onPromptChipActivated() end
	local onChipExhausted
	local onComposerChanged = chatSessionCore.setComposerText
	local onPrefilledComposerText = chatSessionCore.setPrefilledComposerText
	local guidanceText
	local flag = false
	local isSendGatedNow = neverGateSend

	if not FFlagBuildEnableFTUXChips and not FFlagBuildRequestPromptChipsOnEdit then
		return {
			promptChips = promptChips,
			isPromptChipsLoading = isPromptChipsLoading,
			onPromptChipActivated = onPromptChipActivated,
			onPromptChipExhausted = onChipExhausted,
			onComposerChanged = onComposerChanged,
			onPrefilledComposerText = onPrefilledComposerText,
			guidanceText = guidanceText,
			isSendGated = flag,
			isSendGatedNow = isSendGatedNow,
		}
	end

	local buildPromptChipsStore = GetBuildPromptChipsStore()

	local v = FFlagBuildEnableFTUXChips
		and not isChatReadOnly
		and chatSessionCore.isHistoryHydrationComplete
		and not chatSessionCore.isHistoryLoading
		and #chatSessionCore.messages == 0
	local sessionKey = `{target.universeId or 0}:{target.placeId or 0}:{target.sessionId or "new"}`

	local sessionId = if FFlagBuildExperienceFTUXChipConversationIdTelemetry
		then chatSessionCore.currentSessionId
		else target.sessionId
	local telemetryGranularity = React.useMemo(
		function()
			return {
				universeId = target.universeId,
				placeId = target.placeId,
				conversationId = sessionId,
			}
		end,
		{ target.universeId or 0, target.placeId or 0, sessionId or "" }
	)
	local buildPromptChipRequests = useBuildPromptChipRequests(buildPromptChipsStore, {
		isActive = v,
		sessionKey = sessionKey,
		shouldRequestInitialChips = v,
		telemetryGranularity = telemetryGranularity,
	})
	local ref = React.useRef(nil)
	local state = 0
	local function fn(_: number) end
	local state2 = false
	local function fn2(_: boolean) end
	local ref2 = { current = false }
	local ref3 = { current = 0 }
	local ref4 = { current = false }
	local ref5 = { current = 0 }
	local ref6 = { current = 0 }
	if FFlagBuildExperienceFTUXChipSendGuidance or FFlagSendTemplateContextWithPrompt then
		ref5 = React.useRef(0)
	end
	if FFlagBuildExperienceFTUXChipSendGuidance then
		state, fn = React.useState(0)
		state2, fn2 = React.useState(false)
		ref2 = React.useRef(false)
		ref3 = React.useRef(0)
		ref4 = React.useRef(false)
		ref6 = React.useRef(0)
		React.useEffect(function()
			ref3.current = 0
			ref5.current = if FFlagSendTemplateContextWithPrompt then ref5.current + 1 else 0

			ref6.current = 0
			fn(0)
			fn2(false)
			ref2.current = false
			ref.current = nil
		end, { sessionKey })
		onPrefilledComposerText = React.useCallback(function(prefilledComposerText: string)
			if prefilledComposerText ~= "" then
				ref2.current = true
				fn2(true)
			end
			chatSessionCore.setPrefilledComposerText(prefilledComposerText)
		end, { chatSessionCore.setPrefilledComposerText })
	end

	if FFlagBuildEnableFTUXChips then
		local signalState = SignalsReact.useSignalState(buildPromptChipsStore.getChips)
		local signalState2 = SignalsReact.useSignalState(buildPromptChipsStore.getStatus)
		promptChips = if v then signalState else {}

		isPromptChipsLoading = v and signalState2 == promptChipsStatus.PROMPT_CHIPS_STATUS.Loading
		if FFlagSendTemplateContextWithPrompt then
			React.useEffect(function()
				local ftuxChipSelection2 = ftuxChipSelection
				ftuxChipSelection2.reset()
				if v and chatSessionCore.ftuxRetrySelection ~= nil then
					ftuxChipSelection2.restore(chatSessionCore.ftuxRetrySelection)
				end
				return function()
					ftuxChipSelection2.reset()
					ref5.current += 1
				end
			end, { sessionKey, v, ftuxChipSelection, chatSessionCore.ftuxRetrySelection })
		end
		onPromptChipActivated = React.useCallback(
			function(p)
				local value = chatSessionCore.composerText:getValue()
				if FFlagBuildExperienceFTUXChipSendGuidance or FFlagSendTemplateContextWithPrompt then
					ref5.current += 1
				end
				local current = ref5.current
				local refCurrent = ref6.current
				buildPromptChipRequests.requestChipsForSelection(value, p, function(expected)
					if
						(
							not FFlagBuildExperienceFTUXChipSendGuidance and not FFlagSendTemplateContextWithPrompt
							or current == ref5.current
						)
						and chatSessionCore.composerText:getValue() == value
					then
						ref.current = expected
						if FFlagSendTemplateContextWithPrompt then
							ftuxChipSelection.addChip(p.id or p.value, value)
							ftuxChipSelection.setResolvedPrompt(expected, value)
						end
						chatSessionCore.setComposerText(expected)

						if
							FFlagBuildExperienceFTUXChipSendGuidance
							and refCurrent == ref6.current
							and v
							and expected ~= value
						then
							ref3.current = math.min(ref3.current + 1, 4)
							fn(ref3.current)
						end
					end
				end)
			end,
			{
				chatSessionCore.composerText,
				chatSessionCore.setComposerText,
				buildPromptChipRequests,
				ref,
				ref5,
				ref6,
				v,
				ftuxChipSelection,
			}
		)
		if FFlagBuildExperienceFTUXChipExhaustedTelemetry or FFlagBuildFTUXChipInfiniteScroll then
			onChipExhausted = buildPromptChipRequests.onChipExhausted
		end
	end

	if
		FFlagBuildExperienceFTUXChipSendGuidance
		and v
		and #chatSessionCore.composerImages == 0
		and #chatSessionCore.composerResourceAttachments == 0
		and (#promptChips > 0 or isPromptChipsLoading)
	then
		local flag2 = state == 0 and chatSessionCore.composerText:getValue() ~= ""

		guidanceText = if state2 or flag2 then nil else list[state + 1]
		flag = not state2 and not flag2 and state < 3
	end
	if FFlagBuildExperienceFTUXChipSendGuidance then
		ref4.current = flag

		isSendGatedNow = React.useCallback(function()
			return ref4.current and not ref2.current and ref3.current < 3
		end, {})
	end

	if FFlagBuildRequestPromptChipsOnEdit or FFlagBuildExperienceFTUXChipSendGuidance then
		onComposerChanged = React.useCallback(
			function(composerText: string)
				chatSessionCore.setComposerText(composerText)
				if ref.current == composerText then
					ref.current = nil
					return
				end
				ref.current = nil
				if FFlagBuildExperienceFTUXChipSendGuidance then
					ref6.current += 1
				end
				if FFlagBuildExperienceFTUXChipSendGuidance then
					ref2.current = true
					fn2(true)
				end
				if FFlagBuildRequestPromptChipsOnEdit then
					buildPromptChipRequests.requestChipsForEdit(composerText)
				end
			end,
			{ chatSessionCore.setComposerText, buildPromptChipRequests, ref, v }
		)
	end

	return {
		promptChips = promptChips,
		isPromptChipsLoading = isPromptChipsLoading,
		onPromptChipActivated = onPromptChipActivated,
		onPromptChipExhausted = onChipExhausted,
		onComposerChanged = onComposerChanged,
		onPrefilledComposerText = onPrefilledComposerText,
		guidanceText = guidanceText,
		isSendGated = flag,
		isSendGatedNow = isSendGatedNow,
	}
end

local function useChatOpen(target)
	local ref = React.useRef(nil)
	if target.chatOpenId ~= nil then
		ref.current = target.chatOpenId
	end
	local current = ref.current

	if current ~= nil then
		CreatorAgentChat.chatOpenTelemetry.open(current, target.universeId)
		if target.universeId ~= nil then
			CreatorAgentChat.chatOpenTelemetry.setUniverseId(current, target.universeId)
		end
	end
	React.useEffect(function()
		if current == nil then
			return nil
		end
		local current2 = current
		return function()
			CreatorAgentChat.chatOpenTelemetry.close(current2)
		end
	end, { current })
	return current
end

local function useChatOpenSessionLink(chatOpenId: string?, target, currentSessionId: string?)
	local ref = React.useRef(nil)
	local sessionId = currentSessionId or target.sessionId

	if chatOpenId ~= nil then
		CreatorAgentChat.chatOpenTelemetry.setSessionId(chatOpenId, sessionId)
	end
	React.useEffect(function()
		if chatOpenId == nil or sessionId == nil then
			return
		end
		local current = ref.current
		if current == nil or current.chatOpenId ~= chatOpenId or current.sessionId ~= sessionId then
			ref.current = { chatOpenId = chatOpenId, sessionId = sessionId }
			sendBuildExperienceEvent("CHAT_SESSION_LINKED", {
				universeId = target.universeId,
				placeId = target.placeId,
				conversationId = sessionId,
				chatOpenId = chatOpenId,
			})
		end
	end, { chatOpenId, sessionId })
end

local function useAdCampaignCreatedToastView(universeId: number?, conversationId: string?, onOpenGetUsersPage)
	local callback = React.useCallback(function()
		sendBuildExperienceEvent("AD_CAMPAIGN_VIEW_CLICK", {
			universeId = universeId,
			conversationId = conversationId,
		}, { context = "success_toast", isInExperience = game.GameId == 0 and "false" or "true" })
		if onOpenGetUsersPage ~= nil then
			onOpenGetUsersPage()
		end
	end, { universeId, conversationId, onOpenGetUsersPage })
	return if onOpenGetUsersPage ~= nil then callback else nil
end

local function useCreatorCreditUpsell(
	data,
	chatSessionCore,
	modelPicker,
	state,
	onOpenCreatorCreditPage,
	chatOpenId: string?
)
	local currentSessionId = chatSessionCore.currentSessionId or data.target.sessionId
	local isFocusedForCardTelemetry = data.isFocusedForCardTelemetry ~= false

	local telemetry = if FFlagBuildExperienceAdsAndRobuxTelemetry
		then React.useMemo(function()
			return {
				context = "chat_card",
				granularity = {
					universeId = data.target.universeId,
					placeId = data.target.placeId,
					conversationId = currentSessionId,
					chatOpenId = chatOpenId,
				},
				isSurfaceVisible = isFocusedForCardTelemetry,
			}
		end, { data.target.universeId, data.target.placeId, currentSessionId, chatOpenId, isFocusedForCardTelemetry })
		else nil

	local v = if FFlagBuildExperienceAdsAndRobuxTelemetry
		then React.useCallback(function()
			if onOpenCreatorCreditPage ~= nil then
				onOpenCreatorCreditPage("chat_card")
			end
		end, { onOpenCreatorCreditPage })
		else nil

	return useCreatorCreditChatUpsellViewModel({
		namedTier = FFlagBuildExperienceModelPicker
			and modelPicker
			and modelPicker.selectedId == "advanced"
			and (not modelPicker.internalTesting or not modelPicker.internalTesting.isSelected)
			and "advanced"
			or nil,

		onOpenCreatorCreditPage = if v ~= nil and onOpenCreatorCreditPage ~= nil then v else onOpenCreatorCreditPage,

		outOfCreditsPromptFailureCount = if FFlagBuildExperienceModelPicker
			then (if chatSessionCore.fundingFailure then chatSessionCore.fundingFailure.count else nil)
			else state.count,
		outOfCreditsPromptFailureReason = if FFlagBuildExperienceModelPicker
			then (if chatSessionCore.fundingFailure then chatSessionCore.fundingFailure.reason else nil)
			else state.reason,
		isAssistantResponding = chatSessionCore.isAssistantResponding,
		telemetry = telemetry,
	})
end

local function useChatPromptDraft(data, chatSessionCore, promptChipViewModel)
	if FFlagBuildExperienceMonetizationNativeUI then
		useBuildPromptDraft(
			data.target.universeId,
			data.target.sessionId,
			promptChipViewModel.onPrefilledComposerText,
			chatSessionCore.sendMessage,
			data.isFocused ~= false,
			if FFlagBuildExperienceDeveloperProductContext then chatSessionCore else nil,
			FFlagBuildChatAttachmentTelemetry and "build_chat_page" or nil
		)
	elseif FFlagBuildExperienceManageDevProduct or FFlagBuildInspirationTab then
		useBuildPromptDraft(
			data.target.universeId,
			data.target.sessionId,
			promptChipViewModel.onPrefilledComposerText,
			chatSessionCore.sendMessage,
			nil,
			if FFlagBuildExperienceDeveloperProductContext then chatSessionCore else nil,
			FFlagBuildChatAttachmentTelemetry and "build_chat_page" or nil
		)
	end
end

local function useBuildChatPageViewModel(data)
	local tokens = useTokens()
	local universeSummary = useUniverseSummary(data.target.universeId)
	local buildOverflowMenuStore = GetBuildOverflowMenuStore()
	local creatorAgentResumeStore = GetCreatorAgentResumeStore()
	local selectedChipGroupName, setSelectedChipGroupName = React.useState(nil)
	local isChatScrollable, setIsChatScrollable = React.useState(false)
	local state = false
	local function fn(_) end
	if FFlagBuildExperienceCompactEmptyState then
		state, fn = React.useState(false)
	end

	local state2, setState = React.useState(nil)
	local state3, setState2 = React.useState(function()
		return buildAppStorageKey and BuildAppStorage.isPushNotificationsUpsellDismissedPermanently()
	end)
	local isPushNotificationsRequestPending, setIsPushNotificationsRequestPending = React.useState(false)
	local shouldOpenPushNotificationsSettings, setShouldOpenPushNotificationsSettings = React.useState(false)
	local state4, setState3 = React.useState(
		function()
			return buildAppStorageKey and BuildAppStorage.wasPushNotificationsUpsellShownToday()
		end
	)
	local state5, setState4 = React.useState(false)
	local ref = React.useRef(false)

	local state6, setState5 = React.useState(getKeyboardTop()) -- inferred equivalent call
	local state7, setState6 = React.useState(0)

	local callback = React.useCallback(function()
		return PermissionsProtocol.default:hasPermissions({
			PermissionsProtocol.Permissions.POST_NOTIFICATIONS,
		}):andThen(function(p)
			if ref.current then
				setState(p.status)
				if p.status == PermissionsProtocol.Status.AUTHORIZED then
					setShouldOpenPushNotificationsSettings(false)
				end
			end
		end, function() end)
	end, {})

	React.useEffect(function()
		ref.current = true
		callback()

		local connection = MessageBusService:Subscribe(messageId, callback, false, true)
		return function()
			ref.current = false
			connection:Disconnect()
		end
	end, { callback })

	local onNotifyMe = React.useCallback(function()
		if isPushNotificationsRequestPending then
			return
		end

		setIsPushNotificationsRequestPending(true)
		PermissionsProtocol.default:requestPermissions({
			PermissionsProtocol.Permissions.POST_NOTIFICATIONS,
		}):andThen(function(p)
			if not ref.current then
				return
			end
			setState(p.status)
			if p.status == PermissionsProtocol.Status.DENIED then
				setShouldOpenPushNotificationsSettings(true)
			end
			setIsPushNotificationsRequestPending(false)
		end, function()
			if ref.current then
				setIsPushNotificationsRequestPending(false)
			end
		end)
	end, { isPushNotificationsRequestPending })

	local onOpenPushNotificationsSettings = React.useCallback(function()
		default:switchToSettingsApp():catch(function() end)
	end, {})

	local onNotNow = React.useCallback(function()
		if buildAppStorageKey then
			BuildAppStorage.markPushNotificationsUpsellDismissedPermanently()
		end
		setState2(true)
	end, {})

	local callback2 = React.useCallback(function()
		setState5(getKeyboardTop()) -- inferred equivalent call
	end, {})

	React.useEffect(function()
		callback2()
		local onScreenKeyboardVisibleChangedConnection = UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible")
			:Connect(callback2)
		local onScreenKeyboardSizeChangedConnection = UserInputService:GetPropertyChangedSignal("OnScreenKeyboardSize")
			:Connect(callback2)
		local onScreenKeyboardPositionChangedConnection = UserInputService:GetPropertyChangedSignal("OnScreenKeyboardPosition")
			:Connect(callback2)
		return function()
			onScreenKeyboardVisibleChangedConnection:Disconnect()
			onScreenKeyboardSizeChangedConnection:Disconnect()
			onScreenKeyboardPositionChangedConnection:Disconnect()
		end
	end, { callback2 })

	local onPageMetricsChanged = React.useCallback(function(guiObject)
		setState6(guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y)
	end, {})

	local onChatViewportChanged = React.useCallback(function(scrollingFrame)
		local y = scrollingFrame.AbsoluteWindowSize.Y
		setIsChatScrollable(y > 0 and y < scrollingFrame.AbsoluteCanvasSize.Y)
		if FFlagBuildExperienceCompactEmptyState then
			fn(y > 0 and y < 126)
		end
	end, {})

	local keyboardOverlap = if state6 <= 0 or state7 <= 0 then 0 else math.max(0, state7 - state6)
	local isNewGameTarget = data.target.isNewGameTarget == true
	local chatPermissions
	local isChatReadOnly = false
	local v4 = false
	local flag = false
	local isPlaytestDisabled = false
	local isAdUpsellCreateDisabled = false
	if FFlagBuildCheckGamePermissions then
		local gamePermissions, v5 = useGamePermissions({
			universeId = data.target.universeId,
			isNewGame = isNewGameTarget,
		})
		chatPermissions = gamePermissions
		isChatReadOnly = not gamePermissions.canEditOnBuild
		v4 = v5
		flag = not gamePermissions.canEdit
		isPlaytestDisabled = not gamePermissions.canEdit
		isAdUpsellCreateDisabled = not gamePermissions.canAdvertise
	end

	local chatOpenId = if FFlagBuildExperienceChatOpenId then useChatOpen(data.target) else nil
	local target = React.useMemo(
		function()
			return {
				universeId = data.target.universeId,
				placeId = data.target.placeId,
				sessionId = data.target.sessionId,
				experienceName = getHydratedExperienceName(data.target.experienceName, universeSummary), -- inferred equivalent call
				isNewGameTarget = data.target.isNewGameTarget,
				modelSelectionDraftId =
					if FFlagBuildExperienceModelPicker then data.target.modelSelectionDraftId else nil,

				creatorName = data.target.creatorName,
				gameIcon = data.target.gameIcon,
				chatOpenId = if FFlagBuildExperienceChatOpenId then chatOpenId else nil,
			}
		end,
		{
			data.target.universeId,
			data.target.placeId,
			data.target.sessionId,
			data.target.experienceName,
			data.target.isNewGameTarget,
			data.target.modelSelectionDraftId,
			data.target.creatorName,
			data.target.gameIcon,
			universeSummary,
			if FFlagBuildExperienceChatOpenId then chatOpenId else nil,
		}
	)

	local useCallback = React.useCallback
	local function fn2(data2)
		if FFlagBuildExperienceModelPicker and target.modelSelectionDraftId ~= nil then
			GetBuildModelSelectionStore(false).promoteDraft(
				target.modelSelectionDraftId,
				data2.universeId
			)
		end
		if FFlagBuildExperienceChatOpenId and target.chatOpenId ~= nil then
			CreatorAgentChat.chatOpenTelemetry.setUniverseId(target.chatOpenId, data2.universeId)
		end
		if data.onNavigateToResolvedTarget ~= nil then
			data.onNavigateToResolvedTarget({
				universeId = data2.universeId,
				placeId = data2.placeId,
				sessionId = data2.sessionId,
				experienceName = target.experienceName,
				isNewGameTarget = target.isNewGameTarget,
				modelSelectionDraftId = if FFlagBuildExperienceModelPicker then target.modelSelectionDraftId else nil,

				creatorName = target.creatorName,
				gameIcon = target.gameIcon,

				chatOpenId = if FFlagBuildExperienceChatOpenId then target.chatOpenId else nil,
			})
		end
	end
	local v5

	if FFlagBuildExperienceModelPicker then
		v5 = { data.onNavigateToResolvedTarget, target }
	else
		v5 = {
			data.onNavigateToResolvedTarget,
			target.experienceName,
			target.isNewGameTarget,
			target.creatorName,
			target.gameIcon,
			if FFlagBuildExperienceChatOpenId then target.chatOpenId else nil,
		}
	end

	local onProjectResolved = useCallback(fn2, v5)

	local state8, setState7 = React.useState({
		count = 0,
		reason = nil,
	})
	local callback3 = React.useCallback(function(p: number?, reason)
		if p == CreatorAgentChat.ErrorCodes.OutOfCredits then
			setState7(function(p)
				return {
					count = p.count + 1,
					reason = reason,
				}
			end)
		end
	end, {})
	local adUpsellEventStore = if FFlagBuildAdUpsell then GetAdUpsellEventStore(false) else nil

	local onAssistantTurnCompleted = if FFlagBuildAdUpsell
		then React.useCallback(function(p)
			if adUpsellEventStore ~= nil then
				adUpsellEventStore.reportAssistantTurnCompleted(p)
			end
		end, { adUpsellEventStore })
		else nil

	local ftuxChipSelection2
	if FFlagSendTemplateContextWithPrompt then
		ftuxChipSelection2 = React.useMemo(ftuxChipSelection.create, {
			data.target.universeId or 0,
			data.target.placeId or 0,
			data.target.sessionId or "new",
		})
	end
	local chatSessionCore = useChatSessionCore({
		universeId = data.target.universeId,
		placeId = data.target.placeId,
		sessionId = data.target.sessionId,
		autoFocusComposer = not FFlagBuildDisableNewGameComposerAutoFocus and isNewGameTarget,
		createUniverseOnFirstPrompt = isNewGameTarget,
		modelSelectionDraftId = if FFlagBuildExperienceModelPicker then target.modelSelectionDraftId else nil,
		onProjectResolved = onProjectResolved,
		onPromptFailure = if FFlagBuildExperienceModelPicker then nil else callback3,
		trackAdUpsellTurns = FFlagBuildAdUpsell,
		onAssistantTurnCompleted = onAssistantTurnCompleted,
		sendMessageWhen = not isChatReadOnly,
		enablesPromptQueue = if FFlagBuildExperiencePromptQueue then true else nil,
		ftuxChipSelection = ftuxChipSelection2,
	})

	local promptQueue
	if FFlagBuildExperiencePromptQueue then
		promptQueue = usePromptQueue(chatSessionCore, {
			universeId = data.target.universeId,
			isVisible = data.isFocused ~= false,
		})

		local onSend, onQueue = useKeepComposerFocusOnSend({
			enabled = promptQueue ~= nil,
			isOpen = true,
			textBoxRef = chatSessionCore.textBoxRef,
			onSend = if promptQueue ~= nil then promptQueue.onSend else chatSessionCore.sendMessage,
			onQueue = if promptQueue ~= nil then promptQueue.onQueue else nil,
		})
		if promptQueue ~= nil then
			local clone = table.clone(promptQueue)
			clone.onSend = onSend
			clone.onQueue = onQueue
			promptQueue = clone
		end
	end

	if FFlagBuildExperienceChatOpenId then
		useChatOpenSessionLink(chatOpenId, data.target, chatSessionCore.currentSessionId)
	end
	local isChatEmpty = #chatSessionCore.messages == 0
	local universeId = data.target.universeId
	local placeId = data.target.placeId
	local sessionId = data.target.sessionId
	local currentSessionId = chatSessionCore.currentSessionId

	local getDictationTelemetryGranularity
	if FFlagBuildExperienceComposerDictation or FFlagBuildChatAttachmentTelemetry then
		getDictationTelemetryGranularity = useDictationTelemetryGranularity(
			universeId,
			placeId,
			currentSessionId or sessionId
		)
	end

	local cards
	local onChatCarouselSetComposerText
	local onSelectedIndexChanged
	if FFlagBuildChatCardCarousel then
		local callback4
		if FFlagSendTemplateContextWithPrompt then
			callback4 = React.useCallback(function(p)
				local currentFtuxChipSelection = ftuxChipSelection2
				if p == nil then
					currentFtuxChipSelection.reset()
				else
					currentFtuxChipSelection.restore({
						chips = p.chipsUsedForGeneration,
						typedText = false,
						resolvedPrompt = p.prompt,
					})
				end
			end, { ftuxChipSelection2 })
		end

		local v6 = isChatEmpty and not chatSessionCore.isHistoryLoading and not v4
		local callback5
		if FFlagBuildChatCardCarouselTelemetry then
			local ref2 = React.useRef({})
			ref2.current = {
				universeId = universeId,
				placeId = placeId,
				conversationId = currentSessionId or sessionId,
				chatOpenId = chatOpenId,
			}

			callback5 = React.useCallback(
				function()
					return ref2.current
				end,
				{}
			)
		end

		local buildChatCarouselCards = useBuildChatCarouselCards(
			nil,
			callback4,
			data.isFocusedForCarousel ~= false,
			v6,
			callback5
		)
		cards = buildChatCarouselCards.cards
		onSelectedIndexChanged = buildChatCarouselCards.onSelectedIndexChanged
	end
	local promptChipViewModel = usePromptChipViewModel(chatSessionCore, data.target, isChatReadOnly, ftuxChipSelection2)
	if FFlagBuildChatCardCarousel then
		local onPrefilledComposerText = promptChipViewModel.onPrefilledComposerText

		onChatCarouselSetComposerText = React.useCallback(function(composerText: string)
			if composerText == "" then
				chatSessionCore.setComposerText(composerText)
			else
				onPrefilledComposerText(composerText)
			end
		end, { chatSessionCore.setComposerText, onPrefilledComposerText })
	end
	local promptChips = promptChipViewModel.promptChips
	local isPromptChipsLoading = promptChipViewModel.isPromptChipsLoading
	local onPromptChipActivated = promptChipViewModel.onPromptChipActivated
	local onPromptChipExhausted = promptChipViewModel.onPromptChipExhausted
	local onComposerChanged = promptChipViewModel.onComposerChanged
	local isSendGated = promptChipViewModel.isSendGated
	local sendMessage = chatSessionCore.sendMessage
	if FFlagBuildExperienceFTUXChipSendGuidance then
		sendMessage = React.useCallback(function()
			if promptChipViewModel.isSendGatedNow() then
				return false
			end
			return chatSessionCore.sendMessage()
		end, { promptChipViewModel.isSendGatedNow, chatSessionCore.sendMessage })
	end
	local modelPicker
	if FFlagBuildExperienceModelPicker then
		modelPicker = useBuildModelSelection(
			data.target.universeId,
			data.target.modelSelectionDraftId,
			data.modelPicker,
			chatSessionCore.modelSessionModels,
			chatSessionCore.hasPreparedModelSession,
			chatSessionCore.internalTesting
		)
	end

	if FFlagBuildExperienceAnalytics then
		local ref2 = React.useRef(false)

		React.useEffect(function()
			local initialPrompt = data.initialPrompt
			if ref2.current or initialPrompt == nil or initialPrompt == "" then
				return
			end
			chatSessionCore.setComposerText(initialPrompt)
			if chatSessionCore.sendMessage() then
				ref2.current = true
			end
		end, { data.initialPrompt, chatSessionCore.sendMessage, chatSessionCore.setComposerText })
	end

	useChatPromptDraft(data, chatSessionCore, promptChipViewModel)
	local chatPlaytestFooter = useChatPlaytestFooter(chatSessionCore, "BuildChatPlaytestCta")
	local subagentTaskState = chatSessionCore.subagentTaskState
	local hasTaskGroups = subagentTaskState ~= nil and #subagentTaskState.groups > 0

	local userMessage = hasUserMessage(chatSessionCore.messages) -- inferred equivalent call

	local v6 = state2 == PermissionsProtocol.Status.DENIED and not state3 and (not state4 or state5)
	local ref2 = React.useRef(false)

	React.useEffect(
		function()
			if not buildAppStorageKey then
				return function() end
			end

			local isAssistantResponding = v6 and userMessage and chatSessionCore.isAssistantResponding
			if isAssistantResponding and not state5 then
				setState4(true)
				setState3(true)
				BuildAppStorage.markPushNotificationsUpsellShown()
			elseif not isAssistantResponding and state5 then
				setState4(false)
			end

			return function() end
		end,
		{
			v6,
			userMessage,
			chatSessionCore.isAssistantResponding,
			state4,
			state5,
		}
	)

	React.useEffect(function()
		local universeId = data.target.universeId
		local v = ref2.current and not chatSessionCore.isAssistantResponding
		ref2.current = chatSessionCore.isAssistantResponding

		if not v or universeId == nil or universeId == 0 then
			return function() end
		end
		if FFlagBuildAdUpsell then
			task.defer(function()
				if ref.current then
					fetchCachedUniverseSummary(universeId) -- inferred equivalent call
				end
			end)
		else
			fetchCachedUniverseSummary(universeId) -- inferred equivalent call
		end

		return function() end
	end, { data.target.universeId, chatSessionCore.isAssistantResponding })

	React.useEffect(
		function()
			if FFlagBuildExperienceMonetizationNativeUI and data.isFocused == false then
				return
			end
			creatorAgentResumeStore.setActiveTarget({
				universeId = data.target.universeId,
				sessionId = data.target.sessionId,
			})
			return function()
				creatorAgentResumeStore.setActiveTarget(nil)
			end
		end,
		if FFlagBuildExperienceMonetizationNativeUI then {
			creatorAgentResumeStore,
			data.target.universeId or false,
			data.target.sessionId or false,
			data.isFocused ~= false,
		} else { creatorAgentResumeStore, data.target.universeId, data.target.sessionId }
	)

	local callback4 = React.useCallback(function()
		if chatSessionCore.textBoxRef.current then
			chatSessionCore.textBoxRef.current.releaseFocus()
		end
	end, { chatSessionCore.textBoxRef })

	local callback5 = React.useCallback(function(p)
		callback4()
		if data.onOpenCreatorCreditPage ~= nil then
			if FFlagBuildExperienceAdsAndRobuxTelemetry and p ~= nil then
				data.onOpenCreatorCreditPage(p)
			else
				data.onOpenCreatorCreditPage()
			end
		end
	end, { callback4, data.onOpenCreatorCreditPage })
	local onOpenCreatorCreditPage = if data.onOpenCreatorCreditPage ~= nil then callback5 else nil

	local callback6
	if FFlagEnableBuildAdPromotion then
		callback6 = React.useCallback(function()
			callback4()
			if data.onOpenGetUsersPage ~= nil then
				data.onOpenGetUsersPage()
			end
		end, { callback4, data.onOpenGetUsersPage })
	end
	local onOpenGetUsersPage = if data.onOpenGetUsersPage ~= nil then callback6 else nil

	local creatorCreditUpsell = useCreatorCreditUpsell(
		data,
		chatSessionCore,
		modelPicker,
		state8,
		onOpenCreatorCreditPage,
		chatOpenId
	)

	local isPublic = (FFlagBuildAdUpsell or FFlagEnableBuildAdPromotion)
		and GameConfigurationLabels.getAudience(universeSummary) == UniverseConfiguration.PrivacyType.Public

	local resolvedSessionId = if FFlagBuildAdUpsell or FFlagBuildExperienceLibrary
		then getResolvedSessionId(chatSessionCore.messages, data.target.sessionId, data.target.universeId)
		else nil

	local v7
	if FFlagBuildAdUpsell then
		v7 = useAdUpsellChatViewModel({
			messages = chatSessionCore.messages,
			isHistoryExhausted = chatSessionCore.isHistoryExhausted,
			sessionId = resolvedSessionId,
			isPublic = isPublic,
			isPageVisible = data.isFocused ~= false,
			universeId = data.target.universeId,
		})
	else
		v7 = v2
	end

	local onAdCampaignCreatedToastView
	if FFlagBuildExperienceAdsAndRobuxTelemetry then
		onAdCampaignCreatedToastView = useAdCampaignCreatedToastView(
			data.target.universeId,
			resolvedSessionId,
			onOpenGetUsersPage
		)
	end

	local v8
	if FFlagBuildAgentAdCampaignCard then
		v8 = useAgentAdCampaignChatViewModel({
			universeId = data.target.universeId,
			sessionId = resolvedSessionId,
			isPageVisible = data.isFocused ~= false,
		})
	else
		v8 = v3
	end

	local hasPublishAttention
	if FFlagBuildExperienceSuggestedContentRating then
		hasPublishAttention = useSuggestedContentRatingAttention(data.target.universeId, data.isFocusedForRatingDots)
	end

	if FFlagBuildExperienceUnreadService then
		local unreadStore = CreatorAgentChat.getUnreadStore(false)
		React.useEffect(function()
			local universeId = data.target.universeId
			if data.isFocused == false or universeId == nil or universeId <= 0 then
				return nil
			end
			return function()
				unreadStore.acknowledge({ kind = "game", universeId = tostring(universeId), event = "leaveChat" })
			end
		end, { unreadStore, data.isFocused ~= false, data.target.universeId or false })
	end

	local onClose = React.useCallback(function()
		callback4()
		data.onClose()
	end, { callback4, data.onClose })

	local onOverflowMenuAction = React.useCallback(
		function(data2)
			if data2.type == "openPage" then
				callback4()
				if data.onOpenConfigurationPage then
					data.onOpenConfigurationPage(
						data2.page,
						if FFlagBuildPublishSheetReturnOnBack then data2.onReturn else nil
					)
				end
			elseif data2.type == "openInvitePicker" then
				callback4()
				if data.onOpenInvitePicker then
					data.onOpenInvitePicker()
				end
			elseif data2.type == "openInviteManagement" then
				callback4()
				if data.onOpenInviteManagement then
					data.onOpenInviteManagement()
				end
			end
		end,
		{
			callback4,
			data.onOpenConfigurationPage,
			data.onOpenInvitePicker,
			data.onOpenInviteManagement,
		}
	)

	local v9 = if FFlagBuildExperiencePlaytestCardPublishCta
		then React.useCallback(
			function()
				if FFlagBuildExperienceClickEventIds then
					sendBuildExperienceEvent("PUBLISH_CLICK", {
						universeId = data.target.universeId,
						placeId = chatSessionCore.playtestPlaceId,
						conversationId = chatSessionCore.currentSessionId or data.target.sessionId,
					}, { context = "chat_widget" })
				end
				onOverflowMenuAction({ type = "openPage", page = "publish" })
			end,
			{
				onOverflowMenuAction,
				chatSessionCore.playtestPlaceId,
				chatSessionCore.currentSessionId,
				data.target.universeId,
				data.target.sessionId,
			}
		)
		else nil

	local onOpenLibrary = React.useCallback(function()
		callback4()
		if data.onOpenLibrary ~= nil then
			data.onOpenLibrary(resolvedSessionId)
		end
	end, { callback4, data.onOpenLibrary, resolvedSessionId })

	local onPlayActivated = React.useCallback(
		function()
			sendBuildExperienceEvent(
				"PLAYTEST_CLICK",
				{
					universeId = data.target.universeId,
					placeId = chatSessionCore.playtestPlaceId,
					conversationId = if FFlagBuildExperienceClickEventIds
						then chatSessionCore.currentSessionId or data.target.sessionId
						else nil,
				},
				{ context = "app_header" }
			)
			if chatSessionCore.launchPlaytest then
				chatSessionCore.launchPlaytest("BuildChatPage")
			end
		end,
		{
			chatSessionCore.launchPlaytest,
			chatSessionCore.playtestPlaceId,
			chatSessionCore.currentSessionId,
			data.target.universeId,
			data.target.sessionId,
		}
	)

	local onOpenAgentsPage = React.useCallback(function()
		callback4()
		data.onOpenAgentsPage(subagentTaskState or v)
	end, { callback4, data.onOpenAgentsPage, subagentTaskState })

	local onChipActivated = React.useCallback(function(p: string)
		callback4()
		setSelectedChipGroupName(p)
	end, { callback4 })

	local isNewBuildUser = if FFlagBuildExperienceFTUXLandingCard then useIsNewBuildUser() else nil

	return {
		target = target,
		agentSpecVersion = chatSessionCore.agentSpecVersion,
		setAgentSpecVersion = chatSessionCore.setAgentSpecVersion,
		keyboardOverlap = keyboardOverlap,
		onPageMetricsChanged = onPageMetricsChanged,
		selectedChipGroupName = selectedChipGroupName,
		onChipActivated = onChipActivated,
		onChipBottomSheetClose = function()
			setSelectedChipGroupName(nil)
		end,
		onClose = onClose,
		onOpenLibrary = onOpenLibrary,
		isLibraryDisabled = FFlagBuildExperienceLibrary and (data.target.universeId == nil or flag),
		onOverflowMenuAction = onOverflowMenuAction,
		onPlayActivated = onPlayActivated,
		onOpenAgentsPage = onOpenAgentsPage,
		onOpenCreatorCreditPage = onOpenCreatorCreditPage,
		onOpenGetUsersPage = onOpenGetUsersPage,
		onAdCampaignCreatedToastView = onAdCampaignCreatedToastView,
		isUniversePublic = isPublic,
		buildOverflowMenuStore = buildOverflowMenuStore,
		messages = chatSessionCore.messages,
		localToolActions = chatSessionCore.localToolActions,
		answerForm = chatSessionCore.answerForm,
		onSubmitAnswerText = chatSessionCore.submitAnswerText,
		clockBinding = chatSessionCore.clockBinding,
		onPlaytest = chatPlaytestFooter.onPlaytest,
		onPublish = if data.onOpenConfigurationPage ~= nil then v9 else nil,
		isPlaytestLoading = chatPlaytestFooter.isPlaytestLoading,
		isPlaytestDisabled = isPlaytestDisabled,
		showPushNotificationsUpsell = if buildAppStorageKey then state5 and v6 else v6,

		isPushNotificationsRequestPending = isPushNotificationsRequestPending,
		shouldOpenPushNotificationsSettings = shouldOpenPushNotificationsSettings,
		onNotifyMe = onNotifyMe,
		onOpenPushNotificationsSettings = onOpenPushNotificationsSettings,
		onNotNow = onNotNow,
		showBuyMoreRobuxCard = creatorCreditUpsell.showBuyMoreRobuxCard,
		buyMoreRobuxCardTitle = creatorCreditUpsell.buyMoreRobuxCardTitle,
		buyMoreRobuxCardDescription = creatorCreditUpsell.buyMoreRobuxCardDescription,
		buyMoreRobuxCardPrimaryActionText = creatorCreditUpsell.buyMoreRobuxCardPrimaryActionText,
		onBuyMoreRobuxCardPrimaryAction = creatorCreditUpsell.onBuyMoreRobuxCardPrimaryAction,
		buyMoreRobuxCardSecondaryActionText = creatorCreditUpsell.buyMoreRobuxCardSecondaryActionText,
		onBuyMoreRobuxCardSecondaryAction = creatorCreditUpsell.onBuyMoreRobuxCardSecondaryAction,
		adUpsellCards = v7.adUpsellCards,
		adUpsellCongratsAnchorIndex = v7.adUpsellCongratsAnchorIndex,
		adUpsellFreePromotionsRemaining = v7.adUpsellFreePromotionsRemaining,
		isAdUpsellCreatePending = v7.isAdUpsellCreatePending,
		isAdUpsellCreateDisabled = isAdUpsellCreateDisabled,
		isAdCampaignSheetOpen = v7.isAdCampaignSheetOpen,
		hasAdCampaignCreateError = v7.hasAdCampaignCreateError,
		adCampaignCreateErrorKind = v7.adCampaignCreateErrorKind,
		adCampaignAttemptedOption = if FFlagBuildAdsFundedNotCreatedError then v7.adCampaignAttemptedOption else nil,

		adCampaignDurationDays = v7.adCampaignDurationDays,
		adCampaignEstimatedPriceRobux = v7.adCampaignEstimatedPriceRobux,
		adCampaignOffers = v7.adCampaignOffers,
		adCampaignRunStartTimeMs = v7.adCampaignRunStartTimeMs,
		adCampaignRunEndTimeMs = v7.adCampaignRunEndTimeMs,
		isAdCampaignCreatedToastVisible = v7.isAdCampaignCreatedToastVisible,
		onAdCampaignCreatedToastDismiss = v7.onAdCampaignCreatedToastDismiss,
		onAdUpsellCreate = v7.onAdUpsellCreate,
		onAdUpsellDismiss = v7.onAdUpsellDismiss,
		onAdUpsellImpression = v7.onAdUpsellImpression,
		onAdCampaignSheetClose = v7.onAdCampaignSheetClose,
		onAdCampaignSheetCreate = v7.onAdCampaignSheetCreate,
		isAgentAdCampaignSheetOpen = v8.isSheetOpen,
		isAgentAdCampaignCreatePending = v8.isCreatePending,
		hasAgentAdCampaignCreateError = v8.hasCreateError,
		agentAdCampaignCreateErrorKind = v8.createErrorKind,
		agentAdCampaignOffers = v8.campaignOffers,
		agentAdCampaignRunStartTimeMs = v8.runStartTimeMs,
		onAgentAdCampaignOfferSelected = v8.onOfferSelected,
		getAgentAdCampaignCardState = v8.getCardState,
		isAgentAdCampaignCreateDisabled = if isAdUpsellCreateDisabled then v3.isCreateDisabled else v8.isCreateDisabled,
		agentAdCampaignAttemptedOption = v8.attemptedOption,
		onAgentAdCampaignActive = if isAdUpsellCreateDisabled then nil else onOpenGetUsersPage,
		onAgentAdCampaignSheetClose = v8.onSheetClose,
		onAgentAdCampaignSheetCreate = v8.onSheetCreate,
		isAdUpsellVisible = data.isFocused ~= false,
		isChatEmpty = isChatEmpty,
		isEmptyStateBottomAligned = if FFlagBuildExperienceCompactEmptyState then state else nil,
		chatCarouselCards = cards,
		onChatCarouselSetComposerText = onChatCarouselSetComposerText,
		onChatCarouselSelectedIndexChanged = onSelectedIndexChanged,
		isHistoryLoading = chatSessionCore.isHistoryLoading or v4,
		isNewBuildUser = isNewBuildUser,
		isNewGameTarget = isNewGameTarget,
		hasPublishedTurn = chatSessionCore.hasPublishedTurn,
		hasPublishedVersion = universeSummary ~= nil and universeSummary.isActive,
		hasPublishAttention = hasPublishAttention,
		hasTaskGroups = hasTaskGroups,
		taskState = subagentTaskState,
		scrollingFrameRef = chatSessionCore.setScrollingFrame,
		anchorScrollToInstance = chatSessionCore.anchorScrollToInstance,
		onChatViewportChanged = onChatViewportChanged,
		isChatScrollable = isChatScrollable,
		modelPicker = modelPicker,
		composerText = chatSessionCore.composerText,
		composerErrorText = chatSessionCore.composerErrorText,
		onComposerChanged = onComposerChanged,
		ftuxGuidanceText = promptChipViewModel.guidanceText,
		isFtuxSendGated = if FFlagBuildExperienceFTUXChipSendGuidance then isSendGated else nil,
		promptChips = promptChips,
		isPromptChipsLoading = isPromptChipsLoading,
		onPromptChipActivated = onPromptChipActivated,
		onPromptChipExhausted = onPromptChipExhausted,
		getDictationTelemetryGranularity = getDictationTelemetryGranularity,
		isDictationSurfaceVisible =
			if FFlagBuildExperienceComposerDictation then data.isDictationSurfaceVisible ~= false else nil,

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
		onSend = if promptQueue ~= nil
			then function()
				if FFlagBuildExperienceFTUXChipSendGuidance and promptChipViewModel.isSendGatedNow() then
					return false
				end
				return promptQueue.onSend()
			end
			else sendMessage,

		onStop = chatSessionCore.stopAssistantResponse,
		promptQueue = promptQueue,
		statusChipGap = tokens.Gap.Small,
		paddingBottom = tokens.Padding.Small + keyboardOverlap,
	}
end

return useBuildChatPageViewModel