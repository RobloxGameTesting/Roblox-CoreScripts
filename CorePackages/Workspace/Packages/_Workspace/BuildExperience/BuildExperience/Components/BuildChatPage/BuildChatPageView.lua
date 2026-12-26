local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local ModelPickerTypes = require(BuildExperience.Components.ModelPicker.ModelPickerTypes)
local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local FFlagBuildExperienceCompactEmptyState = require(BuildExperience.Flags.FFlagBuildExperienceCompactEmptyState)
local FFlagBuildExperienceComposerDictation = require(BuildExperience.Flags.FFlagBuildExperienceComposerDictation)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local FFlagBuildExperienceFTUXChipSendGuidance = require(BuildExperience.Flags.FFlagBuildExperienceFTUXChipSendGuidance)

local FFlagBuildExperienceFTUXChipComposerPlaceholder = require(BuildExperience.Flags.FFlagBuildExperienceFTUXChipComposerPlaceholder)
local FFlagBuildEnableFTUXChips = require(BuildExperience.Flags.FFlagBuildEnableFTUXChips)

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildAdUpsell = require(BuildExperience.Flags.FFlagBuildAdUpsell)
local FFlagBuildAdUpsellPinned = require(BuildExperience.Flags.FFlagBuildAdUpsellPinned)
local FFlagBuildExperienceFTUXLandingCard = require(BuildExperience.Flags.FFlagBuildExperienceFTUXLandingCard)
local FFlagBuildChatPasteAsAttachment = require(BuildExperience.Flags.FFlagBuildChatPasteAsAttachment)
local FFlagBuildChatAttachPhotos = require(BuildExperience.Flags.FFlagBuildChatAttachPhotos)
local FFlagBuildChatAttachTextFiles = require(BuildExperience.Flags.FFlagBuildChatAttachTextFiles)
local FFlagBuildAdsManagerUniverseUrl = require(BuildExperience.Flags.FFlagBuildAdsManagerUniverseUrl)
local FFlagBuildAgentAdCampaignCard = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignCard)
local FFlagBuildChatHideNewGameHeader = require(BuildExperience.Flags.FFlagBuildChatHideNewGameHeader)

local chatConstants = require(BuildExperience.Chat.chatConstants)
local ChatPermissionsContext = require(BuildExperience.Chat.ChatPermissionsContext)
local ChatScrollAnchorContext = require(BuildExperience.Chat.ChatScrollAnchorContext)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local PromptQueueUiTypes = require(BuildExperience.PromptQueue.PromptQueueUiTypes)

local ChatCardEmphasisPositionProvider = require(BuildExperience.Components.Chat.ChatCardEmphasis.ChatCardEmphasisPositionProvider)
local BuildEmptyState = require(BuildExperience.Components.BuildEmptyState.BuildEmptyState)
local BuildChatCarousel = require(BuildExperience.Components.BuildChatCarousel.BuildChatCarousel)
local BuildChatCarouselTypes = require(BuildExperience.Components.BuildChatCarousel.BuildChatCarouselTypes)
local FFlagBuildChatCardCarousel = require(BuildExperience.Flags.FFlagBuildChatCardCarousel)
local enabled = CreatorAgentChat.experimentOverride.isEnabled()

local AgentSpecDebugSheet =
	if enabled then require(BuildExperience.Components.AgentSpecDebug.AgentSpecDebugSheet) else nil

local BuildOverflowMenuButton = require(BuildExperience.Components.BuildPillMenu.BuildOverflowMenuButton)
local PlayButton = require(BuildExperience.Components.PlayButton.PlayButton)
local BuyMoreRobuxCard = require(BuildExperience.Components.Chat.BuyMoreRobuxCard)
local ChatActions = require(BuildExperience.Components.Chat.ChatActions)
local ChatMessageList = require(BuildExperience.Components.Chat.ChatMessageList)
local AnswerFormContainer = require(BuildExperience.Components.AnswerForm.AnswerFormContainer)
local PushNotificationsUpsellCard = require(BuildExperience.Components.Chat.PushNotificationsUpsellCard)

local AdUpsellMilestoneContainer = if FFlagBuildAdUpsell
	then require(BuildExperience.Components.Ads.AdUpsellMilestone.AdUpsellMilestoneContainer)
	else nil

local CreateAdCampaignSheetContainer = if FFlagBuildAdUpsell
	then require(BuildExperience.Components.Ads.CreateAdCampaignSheet.CreateAdCampaignSheetContainer)
	else nil

local AdCampaignCreatedToast =
	if FFlagBuildAdUpsell then require(BuildExperience.Components.Ads.AdCampaignCreatedToast) else nil

local ChatSessionTelemetryGranularityContext = if FFlagBuildChatAttachmentTelemetry
	then require(BuildExperience.Chat.ChatSessionTelemetryGranularityContext)
	else nil

local GetBuildOverflowMenuStore = require(BuildExperience.Stores.GetBuildOverflowMenuStore)

local createBuildOverflowMenuStore = require(BuildExperience.Stores.GetBuildOverflowMenuStore.createBuildOverflowMenuStore)
local FFlagBuildExperienceLibrary = require(parent.SharedFlags).FFlagBuildExperienceLibrary
local FFlagBuildAdsFundedNotCreatedError = require(parent.SharedFlags).FFlagBuildAdsFundedNotCreatedError
local useChatSessionCore = require(BuildExperience.Chat.useChatSessionCore)
local FFlagEnableBuildAdPromotion = require(BuildExperience.Flags.FFlagEnableBuildAdPromotion)

local FFlagBuildExperienceSuggestedContentRating = require(BuildExperience.Flags.FFlagBuildExperienceSuggestedContentRating)

local FFlagBuildExperienceChatAccordionScrollAnchor = require(BuildExperience.Flags.FFlagBuildExperienceChatAccordionScrollAnchor)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local useGamePermissions = require(BuildExperience.useGamePermissions)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local useScrollPerformanceTracker = require(BuildExperience.Telemetry.useScrollPerformanceTracker)
local FFlagBuildExperienceAdsAndRobuxTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceAdsAndRobuxTelemetry)

local Divider = Foundation.Divider
local IconButton = Foundation.IconButton
local ScrollView = Foundation.ScrollView
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant
local InputSize = Foundation.Enums.InputSize
local useTokens = Foundation.Hooks.useTokens

local function groupAdUpsellCardsByAnchorIndex(adUpsellCards)
	local result = {}
	for _, adUpsellCard in adUpsellCards do
		if adUpsellCard.anchorIndex ~= nil then
			local list = result[adUpsellCard.anchorIndex] or {}
			table.insert(list, adUpsellCard)
			result[adUpsellCard.anchorIndex] = list
		end
	end
	return result
end

local function renderAdUpsells(props, chatMessageList, scrollingFrameRef, adUpsellCongrats: string?)
	local clone = table.clone(chatMessageList)
	if FFlagBuildAdUpsell and FFlagBuildAdUpsellPinned and props.adUpsellCongratsAnchorIndex ~= nil then
		clone.AdUpsellCongrats = React.createElement(Text, {
			LayoutOrder = props.adUpsellCongratsAnchorIndex * chatConstants.MESSAGE_LAYOUT_ORDER_STRIDE + 1,
			Text = adUpsellCongrats,
			tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-emphasis",
			testId = "AdUpsellCongrats",
		})
	end
	if FFlagBuildAdUpsell and not FFlagBuildAdUpsellPinned then
		local result = groupAdUpsellCardsByAnchorIndex(props.adUpsellCards)
		for i, v in result do
			local children = {}
			local list = {}
			for _, v2 in v do
				table.insert(list, v2.id)
				children[v2.id] = React.createElement(AdUpsellMilestoneContainer, {
					anchorId = v2.id,
					order = v2.order,
					isImpressed = v2.isImpressed,
					congratsText = adUpsellCongrats,
					freePromotionsRemaining =
						if FFlagBuildAgentAdCampaignCard then props.adUpsellFreePromotionsRemaining else nil,

					isCreatePending = props.isAdUpsellCreatePending,
					isCreateDisabled = props.isAdUpsellCreateDisabled,
					isPageVisible = props.isAdUpsellVisible,
					onCreate = props.onAdUpsellCreate,
					onDismiss = props.onAdUpsellDismiss,
					onImpression = props.onAdUpsellImpression,
					scrollingFrameRef = scrollingFrameRef,
				})
				children[v2.id] = React.createElement(ChatCardEmphasisPositionProvider, {
					messageOrder = i * chatConstants.MESSAGE_LAYOUT_ORDER_STRIDE + 1,
					segmentOrder = v2.order,
				}, children[v2.id])
			end
			clone[`AdUpsellGroup:{table.concat(list, "|")}`] = React.createElement(View, {
				LayoutOrder = i * chatConstants.MESSAGE_LAYOUT_ORDER_STRIDE + 1,
				tag = "col gap-medium size-full-0 auto-y",
				testId = `AdUpsellGroup.{i}`,
			}, children)
		end
	end

	local children = {}
	if FFlagBuildAdUpsell and FFlagBuildAdUpsellPinned then
		for _, adUpsellCard in props.adUpsellCards do
			children[adUpsellCard.id] = React.createElement(AdUpsellMilestoneContainer, {
				anchorId = adUpsellCard.id,
				order = adUpsellCard.order,
				isImpressed = adUpsellCard.isImpressed,
				freePromotionsRemaining =
					if FFlagBuildAgentAdCampaignCard then props.adUpsellFreePromotionsRemaining else nil,

				isCreatePending = props.isAdUpsellCreatePending,
				isCreateDisabled = props.isAdUpsellCreateDisabled,
				isPageVisible = props.isAdUpsellVisible,
				onCreate = props.onAdUpsellCreate,
				onDismiss = props.onAdUpsellDismiss,
				onImpression = props.onAdUpsellImpression,
			})
		end
	end

	return clone, children
end

local function BuildChatPageView(props)
	local hasAnswerForm = props.answerForm ~= nil
	local state = false
	local setState
	if enabled then
		state, setState = React.useState(false)
	end
	local localization = useLocalization({
		composerPlaceholder = if FFlagBuildExperienceFTUXChipComposerPlaceholder and FFlagBuildEnableFTUXChips and (#props.promptChips > 0 or props.isPromptChipsLoading)
			then LocalizationStrings.CHAT_COMPOSER_PLACEHOLDER_ALT
			else LocalizationStrings.CHAT_COMPOSER_PLACEHOLDER,
		adUpsellCongrats = if FFlagBuildAdUpsell
			then (if props.adUpsellFreePromotionsRemaining == 1 then LocalizationStrings.AD_UPSELL_CONGRATS_SINGULAR else {
				LocalizationStrings.AD_UPSELL_CONGRATS,
				promotionCount = props.adUpsellFreePromotionsRemaining,
			})
			else nil,

		adCampaignCreated = if FFlagBuildAdUpsell then LocalizationStrings.ADS_STATS_CREATE_SUCCESS else nil,
		adCampaignCreatedView = if FFlagBuildAdUpsell then LocalizationStrings.AD_CAMPAIGN_CARD_VIEW else nil,
	})
	local tokens = useTokens()
	local ref = React.useRef(nil)
	useScrollPerformanceTracker("LuaApp_Build_Chat_Scroll", ref)

	local scrollingFrameRef = React.useCallback(function(current)
		ref.current = current
		props.scrollingFrameRef(current)
	end, { props.scrollingFrameRef })

	local element
	if FFlagBuildChatCardCarousel and props.chatCarouselCards and props.onChatCarouselSetComposerText then
		element = React.createElement(BuildChatCarousel, {
			cards = props.chatCarouselCards,
			setComposerText = props.onChatCarouselSetComposerText,
			onSelectedIndexChanged = props.onChatCarouselSelectedIndexChanged,
		})
	end

	local isAdUpsellVisible = props.isAdUpsellVisible

	local isAgentAdCampaignCreateDisabled = props.isAgentAdCampaignCreateDisabled
	local messages = props.messages
	local clockBinding = props.clockBinding
	local localToolActions = props.localToolActions
	local emptyState

	if hasAnswerForm then
		emptyState = nil
	elseif element ~= nil then
		emptyState = element
	else
		local createElement = React.createElement
		local props2

		if FFlagBuildExperienceCompactEmptyState then
			props2 = {
				isNewBuildUser = if FFlagBuildExperienceFTUXLandingCard then props.isNewBuildUser else nil,
				isCompact = props.isEmptyStateBottomAligned,
			}
		elseif FFlagBuildExperienceFTUXLandingCard then
			props2 = { isNewBuildUser = props.isNewBuildUser }
		else
			props2 = nil
		end

		emptyState = createElement(BuildEmptyState, props2)
	end

	local v = {
		isPageVisible = isAdUpsellVisible,
		scrollingFrameRef = ref,
		isAgentAdCampaignCreateDisabled = isAgentAdCampaignCreateDisabled,
		messages = messages,
		clockBinding = clockBinding,
		localToolActions = localToolActions,
		emptyState = emptyState,
		isEmptyStateUnpadded = if FFlagBuildChatCardCarousel then element ~= nil else nil,
		isEmptyStateBottomAligned = props.isEmptyStateBottomAligned,
		isHistoryLoading = props.isHistoryLoading,
		onPlaytest = props.onPlaytest,
		onPublish = props.onPublish,
		isPlaytestLoading = props.isPlaytestLoading,
		onAgentAdCampaignOfferSelected =
			if FFlagBuildAgentAdCampaignCard then props.onAgentAdCampaignOfferSelected else nil,

		getAgentAdCampaignCardState = if FFlagBuildAgentAdCampaignCard then props.getAgentAdCampaignCardState else nil,

		onAgentAdCampaignActive = if FFlagBuildAgentAdCampaignCard then props.onAgentAdCampaignActive else nil,
	}

	local chatMessageList = ChatMessageList(v)

	local found = false
	for _, message in props.messages do
		if message.kind == "user_message" then
			found = true
			break
		end
	end

	local v2 = FFlagBuildChatHideNewGameHeader and props.isNewGameTarget and not found
	local MESSAGE_LAYOUT_ORDER_STRIDE = chatConstants.MESSAGE_LAYOUT_ORDER_STRIDE
	if props.showPushNotificationsUpsell and found and props.isAssistantResponding then
		chatMessageList.PushNotificationsUpsell = React.createElement(PushNotificationsUpsellCard, {
			LayoutOrder = (#props.messages + 1) * MESSAGE_LAYOUT_ORDER_STRIDE,
			isRequestPending = props.isPushNotificationsRequestPending,
			shouldOpenSettings = props.shouldOpenPushNotificationsSettings,
			onNotifyMe = props.onNotifyMe,
			onOpenSettings = props.onOpenPushNotificationsSettings,
			onNotNow = props.onNotNow,
		})
	end

	local adUpsells, children = renderAdUpsells(props, chatMessageList, ref, localization.adUpsellCongrats)
	local children2 = adUpsells

	if hasAnswerForm then
		children2.AnswerForm = React.createElement(AnswerFormContainer, {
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
		children2 = {
			ScrollAnchor = React.createElement(
				ChatScrollAnchorContext.Provider,
				{ value = props.anchorScrollToInstance },
				children2
			),
		}
	end
	if FFlagBuildCheckGamePermissions then
		children2 = {
			Permissions = React.createElement(
				ChatPermissionsContext.Provider,
				{ value = props.chatPermissions },
				children2
			),
		}
	end

	local actionBody = React.createElement(View, {
		tag = {
			["composition-content-body size-full-0 auto-y"] = true,
			["col gap-medium"] = props.showBuyMoreRobuxCard or FFlagBuildAdUpsellPinned and #props.adUpsellCards > 0,
		},
		testId = "BuildChatPage.ActionBody",
	}, {
		BuyMoreRobux = if props.showBuyMoreRobuxCard
			then React.createElement(BuyMoreRobuxCard, {
				LayoutOrder = 1,
				title = props.buyMoreRobuxCardTitle,
				description = props.buyMoreRobuxCardDescription,
				primaryActionText = props.buyMoreRobuxCardPrimaryActionText,
				onPrimaryAction = props.onBuyMoreRobuxCardPrimaryAction,
				secondaryActionText = props.buyMoreRobuxCardSecondaryActionText,
				onSecondaryAction = props.onBuyMoreRobuxCardSecondaryAction,
			})
			else nil,

		AdUpsells = if FFlagBuildAdUpsell and FFlagBuildAdUpsellPinned and #props.adUpsellCards > 0
			then React.createElement(View, {
				LayoutOrder = if props.showBuyMoreRobuxCard then 2 else 1,
				tag = "col gap-medium size-full-0 auto-y",
				testId = "BuildChatPage.AdUpsells",
			}, children)
			else nil,

		Footer = if not hasAnswerForm
			then React.createElement(ChatActions, {
				LayoutOrder = if props.showBuyMoreRobuxCard
					then (if FFlagBuildAdUpsellPinned and #props.adUpsellCards > 0 then 3 else 2)
					elseif FFlagBuildAdUpsellPinned and #props.adUpsellCards > 0 then 2
					else nil,

				modelPicker = if FFlagBuildExperienceModelPicker then props.modelPicker else nil,
				composerText = props.composerText,
				composerErrorText = props.composerErrorText,
				onComposerChanged = props.onComposerChanged,
				ftuxGuidanceText = if FFlagBuildExperienceFTUXChipSendGuidance then props.ftuxGuidanceText else nil,
				isFtuxSendGated = if FFlagBuildExperienceFTUXChipSendGuidance then props.isFtuxSendGated else nil,
				promptChips = props.promptChips,
				isPromptChipsLoading = props.isPromptChipsLoading,
				onPromptChipActivated = props.onPromptChipActivated,
				onPromptChipExhausted = props.onPromptChipExhausted,
				dictationSurface = (FFlagBuildExperienceComposerDictation or FFlagBuildChatAttachmentTelemetry)
					and "build_chat_page"
					or nil,

				getDictationTelemetryGranularity = props.getDictationTelemetryGranularity,
				isDictationSurfaceVisible = props.isDictationSurfaceVisible,
				images = props.composerImages,
				onImagesChanged = props.onComposerImagesChanged,
				onRetryImage = props.onRetryComposerImage,
				isSendBlocked = props.isComposerSendBlocked,
				resourceAttachments = props.composerResourceAttachments,
				onAddPastedText = if FFlagBuildChatPasteAsAttachment then props.onAddComposerPastedText else nil,
				onAddPickedTextFiles = if FFlagBuildChatAttachTextFiles then props.onAddComposerPickedTextFiles else nil,

				onAddPickedImages = if FFlagBuildChatAttachPhotos then props.onAddComposerPickedImages else nil,
				onRemoveResourceAttachment = props.onRemoveComposerResourceAttachment,
				placeholder = localization.composerPlaceholder,
				textBoxRef = props.textBoxRef,
				isAssistantResponding = props.isAssistantResponding,
				canStopAssistantResponse = props.canStopAssistantResponse,
				canSendWhileResponding = props.canSendWhileResponding,
				isReadOnly = props.isChatReadOnly,
				onSend = props.onSend,
				onStop = props.onStop,
				promptQueue = props.promptQueue,
			})
			else nil,
	})

	local children3 = React.createElement(View, {
		onAbsolutePositionChanged = props.onPageMetricsChanged,
		onAbsoluteSizeChanged = props.onPageMetricsChanged,
		tag = "col align-x-center size-full bg-surface-0",
		padding = {
			bottom = UDim.new(0, props.paddingBottom),
		},
	}, {
		Header = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "col align-x-center size-full-0 auto-y bg-surface-0" },
			{
				HeaderBar = React.createElement(
					View,
					{
						LayoutOrder = 1,
						tag = "composition-content-header row align-y-center gap-small size-full-0 auto-y padding-y-medium",
						testId = "BuildChatPage.HeaderBar",
					},
					{
						Library = if FFlagBuildExperienceLibrary and not v2
							then React.createElement(IconButton, {
								LayoutOrder = 5,
								icon = IconName.SquaresGridPlus,
								isCircular = true,
								isDisabled = props.isLibraryDisabled,
								onActivated = props.onOpenLibrary,
								size = InputSize.Large,
								testId = "BuildChatPage.LibraryButton",
								variant = ButtonVariant.Utility,
							})
							else nil,

						Back = React.createElement(IconButton, {
							LayoutOrder = 1,
							icon = IconName.ChevronLargeLeft,
							isCircular = true,
							onActivated = props.onClose,
							size = InputSize.Large,
							testId = "BuildChatPage.BackButton",
						}),
						Title = if v2
							then nil
							else React.createElement(Text, {
								LayoutOrder = 2,
								Text = if props.isNewGameTarget
									then chatConstants.BUILD_CHAT_PAGE_TITLE
									else props.target.experienceName,
								tag = "fill text-heading-small text-align-x-left text-truncate-split content-emphasis",
							}),
						Play = if v2
							then nil
							else React.createElement(PlayButton, {
								LayoutOrder = 3,
								activeIcon = IconName.PlaySmall,
								inActiveIcon = IconName.PlaySmall,
								isActive = true,
								isDisabled = props.isNewGameTarget and not props.hasPublishedTurn,
								isUnavailable = props.isPlaytestDisabled,
								onActivated = props.onPlayActivated,
								variant = ButtonVariant.Utility,
							}),
						AgentSpec = if enabled and not v2 and (not FFlagBuildExperienceModelPicker or props.modelPicker == nil)
							then React.createElement(IconButton, {
								LayoutOrder = 5,
								icon = {
									name = IconName.LabBeaker,
									variant = if props.agentSpecVersion ~= nil
										then IconVariant.Filled
										else IconVariant.Regular,
								},
								isCircular = true,
								onActivated = function()
									setState(true)
								end,
								size = InputSize.Large,
								testId = "BuildChatPage.AgentSpecButton",
								variant = ButtonVariant.Utility,
							})
							else nil,

						Overflow = if v2
							then nil
							else React.createElement(BuildOverflowMenuButton, {
								layoutOrder = 6,
								icon = IconName.ThreeDotsHorizontal,
								isDisabled = false,
								hasPublishedTurn = props.hasPublishedTurn,
								hasPublishedVersion = props.hasPublishedVersion,
								hasPublishAttention = if FFlagBuildExperienceSuggestedContentRating
									then props.hasPublishAttention
									else nil,

								target = {
									universeId = props.target.universeId,
									placeId = props.target.placeId,
									sessionId = props.target.sessionId,
									isNewGameTarget = props.isNewGameTarget,
								},
								store = props.buildOverflowMenuStore,
								onAction = props.onOverflowMenuAction,
								onOpenCreatorCreditPage = props.onOpenCreatorCreditPage,
								onOpenGetUsersPage = props.onOpenGetUsersPage,
								isUniversePublic = if FFlagEnableBuildAdPromotion then props.isUniversePublic else nil,
							}),
					}
				),
				Divider = React.createElement(Divider, {
					LayoutOrder = 3,
					Visible = props.isChatScrollable,
					testId = "BuildChatPage.HeaderDivider",
				}),
			}
		),
		Messages = React.createElement(ScrollView, {
			LayoutOrder = 2,
			scrollingFrameRef = scrollingFrameRef,
			onAbsoluteCanvasSizeChanged = props.onChatViewportChanged,
			onAbsoluteWindowSizeChanged = props.onChatViewportChanged,
			tag = {
				["composition-layout-detail"] = true,
				["fill size-full-0"] = true,
			},
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(1, 0, 0, 0),
				ScrollingDirection = Enum.ScrollingDirection.Y,
			},
		}, {
			MessageColumn = React.createElement(View, {
				layout = {
					FillDirection = Enum.FillDirection.Vertical,
					Padding = UDim.new(0, tokens.Size.Size_800),
				},
				tag = {
					["composition-content-body"] = true,
					["size-full"] = props.isChatEmpty and not hasAnswerForm,
					["size-full-0 auto-y padding-y-large"] = not props.isChatEmpty or hasAnswerForm,
				},
				testId = "BuildChatPage.MessageBody",
			}, children2),
		}),
		AgentSpecSheet = if enabled and state
			then React.createElement(AgentSpecDebugSheet, {
				specVersion = props.agentSpecVersion,
				onSave = props.setAgentSpecVersion,
				onClose = function()
					setState(false)
				end,
			})
			else nil,

		Actions = React.createElement(View, {
			LayoutOrder = 3,
			tag = {
				["composition-layout-detail"] = true,
				["size-full-0 auto-y"] = true,
			},
			testId = "BuildChatPage.ActionLayout",
		}, { ActionBody = actionBody }),
		AdCampaignSheet = if FFlagBuildAdUpsell and props.isAdUpsellVisible
			then React.createElement(CreateAdCampaignSheetContainer, {
				universeId = if FFlagBuildAdsManagerUniverseUrl or FFlagBuildExperienceAdsAndRobuxTelemetry
					then props.target.universeId
					else nil,

				isOpen = props.isAdCampaignSheetOpen,
				onClose = props.onAdCampaignSheetClose,
				onCreate = props.onAdCampaignSheetCreate,
				waitForCreateResult = true,
				useLocalRunDates = true,

				isCreatePending = props.isAdUpsellCreatePending,
				hasCreateError = props.hasAdCampaignCreateError,
				createErrorKind = props.adCampaignCreateErrorKind,

				attemptedOption = if FFlagBuildAdsFundedNotCreatedError then props.adCampaignAttemptedOption else nil,
				campaignDurationDays = props.adCampaignDurationDays,
				estimatedPriceRobux = props.adCampaignEstimatedPriceRobux,
				campaignOffers = props.adCampaignOffers,
				runStartTimeMs = props.adCampaignRunStartTimeMs,
				runEndTimeMs = props.adCampaignRunEndTimeMs,
			})
			else nil,

		AgentAdCampaignSheet = if FFlagBuildAgentAdCampaignCard
			then React.createElement(CreateAdCampaignSheetContainer, {
				universeId = if FFlagBuildAdsManagerUniverseUrl or FFlagBuildExperienceAdsAndRobuxTelemetry
					then props.target.universeId
					else nil,

				isOpen = props.isAgentAdCampaignSheetOpen,
				onClose = props.onAgentAdCampaignSheetClose,
				onCreate = props.onAgentAdCampaignSheetCreate,
				waitForCreateResult = true,
				useLocalRunDates = true,
				isCreatePending = props.isAgentAdCampaignCreatePending,
				hasCreateError = props.hasAgentAdCampaignCreateError,
				createErrorKind = props.agentAdCampaignCreateErrorKind,
				campaignOffers = props.agentAdCampaignOffers,
				attemptedOption = props.agentAdCampaignAttemptedOption,
				runStartTimeMs = props.agentAdCampaignRunStartTimeMs,
			})
			else nil,

		AdCampaignCreatedToast = if FFlagBuildAdUpsell and props.isAdCampaignCreatedToastVisible and props.isAdUpsellVisible
			then React.createElement(AdCampaignCreatedToast, {
				actionText = if props.onOpenGetUsersPage ~= nil then localization.adCampaignCreatedView else nil,
				onActionActivated = if FFlagBuildExperienceAdsAndRobuxTelemetry
					then props.onAdCampaignCreatedToastView
					else props.onOpenGetUsersPage,
				onClose = props.onAdCampaignCreatedToastDismiss,
				testId = "AdCampaignCreatedToast",
				title = localization.adCampaignCreated,
			})
			else nil,
	})

	if FFlagBuildChatAttachmentTelemetry and props.getDictationTelemetryGranularity ~= nil then
		return (React.createElement(
			ChatSessionTelemetryGranularityContext.Provider,
			{ value = props.getDictationTelemetryGranularity },
			children3
		))
	end
	return children3
end

return BuildChatPageView