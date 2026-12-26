local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local ModelPickerTypes = require(BuildExperience.Components.ModelPicker.ModelPickerTypes)
local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local FFlagBuildChatPasteAsAttachment = require(BuildExperience.Flags.FFlagBuildChatPasteAsAttachment)
local FFlagBuildChatAttachPhotos = require(BuildExperience.Flags.FFlagBuildChatAttachPhotos)
local FFlagBuildChatAttachTextFiles = require(BuildExperience.Flags.FFlagBuildChatAttachTextFiles)
local FFlagBuildExperienceLibrary = require(parent.SharedFlags).FFlagBuildExperienceLibrary

local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local ReactUtils = require(parent.ReactUtils)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local BuildEmptyState = require(BuildExperience.Components.BuildEmptyState.BuildEmptyState)
local BuildPillMenuPortal = require(BuildExperience.Components.BuildPillMenu.BuildPillMenuPortal)
local BuyMoreRobuxCard = require(BuildExperience.Components.Chat.BuyMoreRobuxCard)
local useChatSheetFundingRecovery = require(script.Parent.useChatSheetFundingRecovery)
local BuildPillMenuPageHost = require(BuildExperience.Components.BuildPillMenu.BuildPillMenuPageHost)
local ChatActions = require(BuildExperience.Components.Chat.ChatActions)
local createComposerDictationTelemetry = require(BuildExperience.Components.Chat.createComposerDictationTelemetry)
local ChatCardEmphasisProvider = require(BuildExperience.Components.Chat.ChatCardEmphasis.ChatCardEmphasisProvider)
local ChatMessageList = require(BuildExperience.Components.Chat.ChatMessageList)
local ChatPermissionsContext = require(BuildExperience.Chat.ChatPermissionsContext)
local ChatScrollAnchorContext = require(BuildExperience.Chat.ChatScrollAnchorContext)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local PromptQueueUiTypes = require(BuildExperience.PromptQueue.PromptQueueUiTypes)
local chatConstants = require(BuildExperience.Chat.chatConstants)
local FFlagBuildExperienceFTUXLandingCard = require(BuildExperience.Flags.FFlagBuildExperienceFTUXLandingCard)
local AnswerFormContainer = require(BuildExperience.Components.AnswerForm.AnswerFormContainer)
local useChatSessionCore = require(BuildExperience.Chat.useChatSessionCore)
local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)

local ChatSessionTelemetryGranularityContext = if FFlagBuildChatAttachmentTelemetry
	then require(BuildExperience.Chat.ChatSessionTelemetryGranularityContext)
	else nil

local FFlagBuildExperienceInGameShell = require(parent.SharedFlags).FFlagBuildExperienceInGameShell
local FFlagBuildExperienceInGameShellComposer = require(parent.SharedFlags).FFlagBuildExperienceInGameShellComposer

local FFlagBuildExperienceChatAccordionScrollAnchor = require(BuildExperience.Flags.FFlagBuildExperienceChatAccordionScrollAnchor)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)

local FFlagBuildChatSheetComposerOnlyBeforeFirstPrompt = require(BuildExperience.Flags.FFlagBuildChatSheetComposerOnlyBeforeFirstPrompt)
local useGamePermissions = require(BuildExperience.useGamePermissions)
local Sheet = Foundation.Sheet
local useScrollPerformanceTracker = require(BuildExperience.Telemetry.useScrollPerformanceTracker)

local DialogSize = Foundation.Enums.DialogSize
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local View = Foundation.View
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local useTokens = Foundation.Hooks.useTokens

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function getSnapPoints(props) -- 1 equivalent call inferred from this helper
	return if props.showsOnlyComposer then nil else props.snapPoints
end

local function getIsContentReversed(props): boolean -- 1 equivalent call inferred from this helper
	return not props.showsOnlyComposer
end

local function ChatSheetContent(props)
	local ref = React.useRef(nil)
	local state
	local setState
	if FFlagBuildExperienceLibrary then
		state, setState = React.useState(nil)
	end
	useScrollPerformanceTracker("LuaApp_Build_Chat_Scroll", ref)

	local scrollingFrameRef = React.useCallback(function(p)
		ref.current = p
		if setState ~= nil then
			setState(p)
		end
		props.setScrollingFrame(p)
	end, { props.setScrollingFrame, setState })

	if FFlagBuildExperienceLibrary then
		React.useEffect(function()
			if props.onFramesChanged ~= nil then
				props.onFramesChanged(props.sheet, state)
			end
		end, { props.onFramesChanged, props.sheet, state })
	end

	return React.createElement(props.sheetComponent.Content, {
		isReversed = not FFlagBuildChatSheetComposerOnlyBeforeFirstPrompt or props.isReversed,
		scrollingFrameRef = scrollingFrameRef,
	}, props.children)
end

local function ChatSheetView(props)
	local hasAnswerForm = props.answerForm ~= nil
	local sheetComponent = props.sheetComponent or Sheet
	local localization = useLocalization({
		composerPlaceholder = LocalizationStrings.CHAT_COMPOSER_PLACEHOLDER,
	})
	local tokens = useTokens()
	local sheet, setSheet = React.useState(nil)
	local ref = setSheet
	if FFlagBuildExperienceMonetizationNativeUI then
		local onClose = props.onClose

		local eventHandlers = React.useMemo(function()
			return {
				[FocusNavigationEventNameEnum.NavigateBack] = {
					handler = InputHandlers.onRelease(function(object)
						onClose()
						object:cancel()
					end),
				},
			}
		end, { onClose })

		local focusRoot = useFocusRoot({
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
			eventMap = eventMap,
			eventHandlers = eventHandlers,
			isAutoFocusRoot = true,
			isFocusable = props.isOpen,
		})

		ref = ReactUtils.useComposedRef(setSheet, focusRoot)
	end
	local children = ChatMessageList({
		messages = props.messages,
		clockBinding = props.clockBinding,
		localToolActions = props.localToolActions,
		emptyState = if not hasAnswerForm
			then React.createElement(
				BuildEmptyState,
				if FFlagBuildExperienceFTUXLandingCard then { isNewBuildUser = props.isNewBuildUser } else nil
			)
			else nil,

		isHistoryLoading = props.isHistoryLoading,
		onPlaytest = props.onPlaytest,
		isPlaytestLoading = props.isPlaytestLoading,
	})
	local creatorCreditRecovery = if FFlagBuildExperienceModelPicker then props.creatorCreditRecovery else nil
	local fundingRecovery
	if creatorCreditRecovery ~= nil and creatorCreditRecovery.card.showBuyMoreRobuxCard then
		local card = creatorCreditRecovery.card
		fundingRecovery = React.createElement(BuyMoreRobuxCard, {
			LayoutOrder = 1,
			title = card.buyMoreRobuxCardTitle,
			description = card.buyMoreRobuxCardDescription,
			primaryActionText = card.buyMoreRobuxCardPrimaryActionText,
			onPrimaryAction = card.onBuyMoreRobuxCardPrimaryAction,
			secondaryActionText = card.buyMoreRobuxCardSecondaryActionText,
			onSecondaryAction = card.onBuyMoreRobuxCardSecondaryAction,
		})
	end
	if hasAnswerForm then
		children.AnswerForm = React.createElement(AnswerFormContainer, {
			LayoutOrder = (#props.messages + 2) * chatConstants.MESSAGE_LAYOUT_ORDER_STRIDE,
			state = props.answerForm,
			actions = props.localToolActions,
			onSubmitText = props.onSubmitAnswerText,
			onStop = props.onStop,
			errorText = props.composerErrorText,
			isReadOnly = props.isChatReadOnly,
		})
	end
	if FFlagBuildExperienceChatAccordionScrollAnchor then
		children = {
			ScrollAnchor = React.createElement(
				ChatScrollAnchorContext.Provider,
				{ value = props.anchorScrollToInstance },
				children
			),
		}
	end
	if FFlagBuildCheckGamePermissions then
		children = {
			Permissions = React.createElement(
				ChatPermissionsContext.Provider,
				{ value = props.chatPermissions },
				children
			),
		}
	end
	local element = React.createElement(View, {
		layout = {
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, tokens.Size.Size_800),
		},
		padding = if FFlagBuildExperienceLibrary and props.reservesHandleSpace == true
			then { top = UDim.new(0, tokens.Size.Size_600) }
			else nil,

		tag = {
			["size-full"] = #props.messages == 0 and not hasAnswerForm,
			["size-full-0 auto-y"] = #props.messages > 0 or hasAnswerForm,
		},
		testId = "ChatSheet.MessageList",
	}, children)

	local composer = React.createElement(ChatActions, {
		LayoutOrder = if fundingRecovery ~= nil then 2 else nil,
		modelPicker = if FFlagBuildExperienceModelPicker then props.modelPicker else nil,
		composerText = props.composerText,
		composerErrorText = props.composerErrorText,
		onComposerChanged = props.onComposerChanged,
		images = props.composerImages,
		onImagesChanged = props.onComposerImagesChanged,
		onRetryImage = props.onRetryComposerImage,
		isSendBlocked = props.isComposerSendBlocked,
		tracksExternalText = props.tracksExternalComposerText,
		resourceAttachments = props.composerResourceAttachments,
		onAddPastedText = if FFlagBuildChatPasteAsAttachment then props.onAddComposerPastedText else nil,
		onAddPickedTextFiles = if FFlagBuildChatAttachTextFiles then props.onAddComposerPickedTextFiles else nil,
		onAddPickedImages = if FFlagBuildChatAttachPhotos then props.onAddComposerPickedImages else nil,
		onRemoveResourceAttachment = props.onRemoveComposerResourceAttachment,
		onActivateResourceAttachment = props.onActivateComposerResourceAttachment,
		placeholder = localization.composerPlaceholder,
		textBoxRef = props.textBoxRef,
		isAssistantResponding = props.isAssistantResponding,
		canStopAssistantResponse = props.canStopAssistantResponse,
		canSendWhileResponding = props.canSendWhileResponding,
		allowsTypingWhileResponding = props.allowsComposerTypingWhileResponding,
		isReadOnly = props.isChatReadOnly,
		dictationSurface = props.dictationSurface,
		getDictationTelemetryGranularity = props.getDictationTelemetryGranularity,
		onSelectionActivated =
			if FFlagBuildExperienceInGameShellComposer then props.onComposerSelectionActivated else nil,

		onCaptureActivated = if FFlagBuildExperienceInGameShellComposer then props.onComposerCaptureActivated else nil,
		onSend = props.onSend,
		onStop = props.onStop,
		promptQueue = props.promptQueue,
	})

	local children2 = React.createElement(sheetComponent.Root, {
		ref = ref,
		isOpen = props.isOpen,
		snapPoints = if FFlagBuildChatSheetComposerOnlyBeforeFirstPrompt then getSnapPoints(props) else props.snapPoints, -- inferred equivalent call
		defaultSnapPointIndex = props.defaultSnapPointIndex,
		onSnapPointChanged = props.onSnapPointChanged,
		size = DialogSize.Large,
		onClose = props.onClose,
	}, {
		Content = React.createElement(
			ChatSheetContent,
			{
				setScrollingFrame = props.scrollingFrameRef,
				sheetComponent = sheetComponent,
				sheet = sheet,
				onFramesChanged = props.onFramesChanged,

				key = FFlagBuildChatSheetComposerOnlyBeforeFirstPrompt
					and props.showsOnlyComposer
					and "ComposerOnlyContent"
					or nil,

				isReversed =
					if FFlagBuildChatSheetComposerOnlyBeforeFirstPrompt then getIsContentReversed(props) else nil, -- inferred equivalent call
			},
			{
				MessageList = if FFlagBuildChatSheetComposerOnlyBeforeFirstPrompt and props.showsOnlyComposer
					then nil
					else element,
			}
		),

		Actions = if not hasAnswerForm
			then React.createElement(sheetComponent.Actions, nil, {
				Footer = if fundingRecovery ~= nil
					then React.createElement(View, { tag = "col gap-medium size-full-0 auto-y" }, {
						FundingRecovery = fundingRecovery,
						Composer = composer,
					})
					else composer,
			})
			else nil,

		CreatorCreditPage = if creatorCreditRecovery ~= nil and creatorCreditRecovery.page ~= nil
			then React.createElement(BuildPillMenuPageHost, creatorCreditRecovery.page)
			else nil,

		TopBarPillMenu = if not FFlagBuildExperienceInGameShell and props.topBarPillMenuTarget ~= nil
			then React.createElement(BuildPillMenuPortal, {
				sheet = sheet,
				target = props.topBarPillMenuTarget,
				onOpenChat = props.onOpenChat,
				testId = "build-pill-menu",
			})
			else nil,
	})

	if FFlagBuildChatAttachmentTelemetry and props.getDictationTelemetryGranularity ~= nil then
		children2 = React.createElement(
			ChatSessionTelemetryGranularityContext.Provider,
			{ value = props.getDictationTelemetryGranularity },
			children2
		)
	end
	return React.createElement(ChatCardEmphasisProvider, nil, children2)
end

return ChatSheetView