local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Roact = require(parent.Roact)
local withStyle = require(parent.UIBlox).Style.withStyle
local memoize = require(parent.AppCommonLib).memoize
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local CoreGui = ReactFocusNavigation.EngineInterface.CoreGui
local FocusNavigationService = ReactFocusNavigation.FocusNavigationService
local FocusBehaviors = require(parent.FocusBehaviors)
local UserInputService = game:GetService("UserInputService")
local IXPService = game:GetService("IXPService")
local RoactNavigation = require(parent.RoactNavigation)

local MessageList = require(script.Parent.MessageList)
local SignalsMigrationConfig = require(AppChat.Flags.SignalsMigrationConfig)
local ReplyComposeBarContainer = require(script.Parent.ReplyComposeBarContainer)
local MessageReactionPicker = require(script.Parent.MessageReactions.MessageReactionPicker)
local MessageReactionsSheet = require(script.Parent.MessageReactions.MessageReactionsSheet)
local FFlagAppChatNewChatInputBar = require(AppChat.Flags.FFlagAppChatNewChatInputBar)

local v = if FFlagAppChatNewChatInputBar
	then require(script.Parent.ChatInputBar)
	else require(script.Parent.ChatInputBarDeprecated)
local UserTypingIndicator = require(script.Parent.UserTypingIndicator)
local result = require(AppChat.Logger):new(script.Name)
local withChatPagePadding = require(AppChat.Contexts.ChatPagePadding.withChatPagePadding)
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local StatusCodes = require(parent.Http).StatusCodes
local DateTime = require(parent.Time).DateTime
local ChatConversationMoreMenu = require(script.Parent.ChatConversationMoreMenu)
local KeyboardOffsetEventHandler = require(script.Parent.KeyboardOffsetEventHandler)
local GlobalLongPressSignal = require(script.Parent.Utils.GlobalLongPressSignal)
local ScrollToLatestButton = require(script.Parent.ScrollToLatest.ScrollToLatestButton)
local FFlagAppChatConsoleFocusFixes = require(AppChat.Flags.FFlagAppChatConsoleFocusFixes)
local FFlagAppChatScrollToLatest = require(AppChat.Flags.FFlagAppChatScrollToLatest)

local GetReplyingToStore = require(AppChat.Stores.GetReplyingToStore)

local SmartSuggestionsChipRowContainer = require(script.Parent.SmartSuggestions.SmartSuggestionsChipRowContainer)
local FFlagAppChatSmartSuggestions = require(AppChat.Flags.FFlagAppChatSmartSuggestions)

local GetEmojiSetsStore = require(AppChat.Stores.GetEmojiSetsStore)
local GetMessageReactionsSheetStore = require(AppChat.Stores.GetMessageReactionsSheetStore)
local FFlagAppChatEnableReactions = require(parent.SharedFlags).FFlagAppChatEnableReactions

local ConversationExitType = require(AppChat.Analytics.Enums.ConversationExitType)
local SendMessageError = require(AppChat.Analytics.Enums.SendMessageError)
local withRoactChatAnalytics = require(AppChat.LegacyAnalytics.withRoactChatAnalytics)
local connectTelemetry = require(AppChat.Telemetry.connectTelemetry)
local ChatConversationTelemetryEvents = require(script.Parent.ChatConversationTelemetryEvents)
local ChatConversationTelemetryLayer = require(AppChat.Telemetry.Layers.ChatConversationTelemetryLayer)
local defineFastFlag = game:DefineFastFlag("AppChatNewChatInputBarIxpEnabled", false)
local defineFastString = game:DefineFastString("AppChatNewChatInputBarIxpLayer", "")
local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local FFlagAppChatMessageTTIMilestones = require(AppChat.Flags.FFlagAppChatMessageTTIMilestones)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)

local ConversationTopModalContainer = require(script.Parent.ConversationTopModalContainer)
local ConversationBottomModalContainer = require(script.Parent.ConversationModal.ConversationBottomModalContainer)

local ChatConversation = Roact.PureComponent:extend("ChatConversation")
ChatConversation.defaultProps = {
	topBarHeight = 0,
	conversationId = nil,
	conversationTitle = nil,
	itemList = {},
	inputBoxRef = nil,
	wideMode = false,
	getOlderMessages = function() end,
	isDebugEnabled = false,
	sendMessage = function() end,
	navigateToToast = function() end,
	markConversationAsRead = function() end,
	postTypingStatus = function() end,
	navigateBack = function() end,
	openViewProfile = function() end,
	updateConversationTitle = function() end,
	openGameDetailsPage = function() end,
	navigateToSquadLobby = function() end,
	onChatInputBarReady = function() end,
	viewProfileOnAvatarPressed = true,
	chatInputPlaceholder = "Say something",
	usersTyping = {},
	invalidMessageTypeText = "PLACEHOLDER This message could not be displayed",
	messageDefaultNoticeText = "PLACEHOLDER Not everyone in this chat can see your message.",
	messageModeratedNoticeText = "PLACEHOLDER Your message was moderated and not sent.",
	newText = "New",
	networkErrorText = "PLACEHOLDER There was a network error, please try again later",
	unknownUserText = "PLACEHOLDER unknown user",
	oneUserTyping = "PLACEHOLDER {DISPLAY_NAME} is typing...",
	twoUsersTyping = "PLACEHOLDER {DISPLAY_NAME_1} and {DISPLAY_NAME_2} are typing...",
	severalUsersTyping = "PLACEHOLDER Several users are typing...",
	bottomModalText = "PLACEHOLDER At this time, Chat is not available with this user.",
	readingMessagesIsEnabled = true,
	onConversationUnmount = function() end,
	chatIsVisible = true,
	moreMenuEnabled = false,

	keyboardOffset = nil,
	replyingToMessageId = nil,
	shouldShowChatInputBar = true,
	shouldDisableChatInputBar = false,
	shouldShowLegacyBottomModal = false,
	telemetry = {
		emit = function() end,
	},
	scrollToTopOnInitialOsaLoad = false,
	isInitialMessageLoading = false,
	displayNamesAvailable = true,
	shouldHideMoreMenuButton = false,
}

function ChatConversation:init()
	self.state = {
		inputBarHeight = 0,
		keyboardOffset = 0,
		conversationBannerHeight = 0,
		messageListHeight = 0,
		bottomModalHeight = 0,
		tooltipText = "",
		scrolledAwayFromLatestConversationId = nil,
	}

	self.inputBoxRef = self.props.inputBoxRef or Roact.createRef()
	self.inputBarRef = Roact.createRef()
	self.conversationViewRef = Roact.createRef()
	self.messageListRef = Roact.createRef()
	self.messageAreaRef = if FFlagAppChatEnableReactions then Roact.createRef() else nil

	self.scrollToLatestRef = { current = nil }
	function self.onScrolledAwayFromLatestChanged(flag: boolean)
		local conversationId = if flag then self.props.conversationId else nil

		if self.isMounted == false then
			return
		end

		self:setState(function(p)
			if p.scrolledAwayFromLatestConversationId == conversationId then
				return nil
			end
			return {
				scrolledAwayFromLatestConversationId = if conversationId ~= nil then conversationId else Roact.None,
			}
		end)
	end

	function self.onScrollToLatestActivated()
		local current = self.scrollToLatestRef.current
		if current then
			current()
		end

		if self.focusNavigationService.focusedGuiObject:getValue() ~= nil then
			local value = self.inputBarRef:getValue()
			if value then
				self.focusNavigationService:focusGuiObject(value)
			end
		end
	end

	function self.getKeyboardOffset()
		if
			UserInputService.OnScreenKeyboardVisible
			and self.inputBoxRef:getValue()
			and self.inputBoxRef:getValue():IsFocused()
		then
			if self.props.keyboardOffset ~= nil then
				return self.props.keyboardOffset
			end

			local value = self.conversationViewRef:getValue()
			if value then
				return value.AbsolutePosition.Y + value.AbsoluteSize.Y - UserInputService.OnScreenKeyboardPosition.Y
			end
		end

		return 0
	end

	function self.updateKeyboardOffset()
		if not self.isMounted then
			return
		end
		local keyboardOffset = self.getKeyboardOffset()
		if self.state.keyboardOffset ~= keyboardOffset then
			self:setState({ keyboardOffset = keyboardOffset })
		end
	end

	function self.onKeyboardOffsetChanged(keyboardOffset)
		if not self.isMounted then
			return
		end

		if not self.inputBoxRef:getValue() or not self.inputBoxRef:getValue():IsFocused() then
			keyboardOffset = 0
		end

		if self.state.keyboardOffset ~= keyboardOffset then
			self:setState({ keyboardOffset = keyboardOffset })
		end
	end

	function self.clearKeyboardOffset()
		self:setState({ keyboardOffset = 0 })
	end

	self.loadNext = memoize(function(callback, p)
		return function()
			local result = callback(p)
			if result then
				result:catch(function()
					self.showNetworkErrorToast()
				end)
			end
		end
	end)

	self.markAsRead = memoize(function(callback, p)
		return function()
			if self.props.readingMessagesIsEnabled then
				callback(p)
			end
		end
	end)

	function self.showNetworkErrorToast()
		self.props.navigateToToast({
			toastProps = {
				toastContent = { toastTitle = self.props.networkErrorText },
			},
		})
	end

	self.onSendChat = memoize(
		function(callback, conversationId, callback2, p, p2, callback3, callback4, p3)
			return function(p4)
				if p2 and p2.source == "friends" then
					result:info("Creating a conversation for friend conversation {} via onSendChat", conversationId)

					local success, result2 = callback3(conversationId, p):await()
					if success and result2 then
						result:debug(
							"Created conversation {} for friend conversation {} via onSendChat",
							result2.id,
							conversationId
						)
						conversationId = result2.id
						callback4(result2.id)
					else
						result:error("Could not create conversation. Error: {}", tostring(result2))
						return
					end
				end

				result:info("Sending message '{}' to conversationId {} via onSendChat", p4, conversationId)
				if FFlagAppChatPerfTracking then
					if FFlagAppChatMessageTTIMilestones then
						AppChatPerfTracker.start(AppChatPerfTracker.Events.MessageSendTTI, {
							conversationId = tostring(conversationId),
						})
					else
						AppChatPerfTracker.start(AppChatPerfTracker.Events.MessageSendToPendingRender, {
							conversationId = tostring(conversationId),
						})
						AppChatPerfTracker.start(AppChatPerfTracker.Events.MessageSendToFinalRender, {
							conversationId = tostring(conversationId),
						})
					end
				end
				local v
				if self.props.replyingToMessageId then
					v = { id = self.props.replyingToMessageId }
				end
				local result2 = callback(conversationId, p4, v)

				if result2 then
					result2:andThen(function(p)
						local v = p and p.StatusCode == StatusCodes.CONFLICT
						if v then
							self.showNetworkErrorToast()
						elseif callback2 then
							callback2(conversationId)
						end
					end)
				elseif callback2 then
					callback2(conversationId)
				end

				self.closeReplying()

				local v2 = {
					messageSentResult = SendMessageError.OtherFailure,
					recipientIds = self.props.recipientIdsSerialized,
				}
				if not result2 then
					p3.emit(ChatConversationTelemetryEvents.ConversationMessageSent, v2)
					return
				end

				result2:andThen(function(p)
					local id

					local repliesToId
					local sender_user_id
					local dateTime
					local targetMessageLength

					local statusCode = p and p.StatusCode
					local messageSentResult

					if not p then
						messageSentResult = SendMessageError.NoResponse
					elseif statusCode == StatusCodes.CONFLICT then
						messageSentResult = SendMessageError.Conflict
					elseif not p.responseBody then
						messageSentResult = SendMessageError.NoResponseBody
					elseif not p.responseBody.messages or #p.responseBody.messages == 0 then
						messageSentResult = SendMessageError.NoMessages
					elseif not p.responseBody.messages[1].status then
						messageSentResult = SendMessageError.NoMessageStatus
					else
						messageSentResult = p.responseBody.messages[1].status
						id = p.responseBody.messages[1].id

						if p.responseBody.messages[1].replies_to then
							local replies_to = p.responseBody.messages[1].replies_to

							repliesToId = replies_to.id
							sender_user_id = replies_to.sender_user_id

							dateTime = tostring(DateTime.fromIsoDate(replies_to.created_at).dateTime)
							if replies_to.content then
								targetMessageLength = #replies_to.content
							else
								targetMessageLength = nil
							end
						end
					end
					p3.emit(ChatConversationTelemetryEvents.ConversationMessageSent, {
						messageSentResult = messageSentResult,
						messageId = id,
						recipientIds = self.props.recipientIdsSerialized,
						targetMessageId = repliesToId,
						targetMessageSenderId = sender_user_id,
						targetMessageSentAt = dateTime,
						targetMessageLength = targetMessageLength,
					})
				end)
					:catch(function()
						p3.emit(ChatConversationTelemetryEvents.ConversationMessageSent, v2)
					end)
			end
		end
	)

	self.onSendBtnClicked = memoize(function(p)
		return function(sendBtnClickResult: string?)
			p.emit(ChatConversationTelemetryEvents.ConversationSendBtnClicked, {
				sendBtnClickResult = sendBtnClickResult,
			})
		end
	end)

	function self.isMoreMenuEnabled()
		return self.props.moreMenuEnabled
	end

	if FFlagAppChatPerfTracking then
		self.reportInputBarReady = function(x: number)
			if self.props.onChatInputBarReady and self.props.shouldShowChatInputBar and x > 0 then
				self.props.onChatInputBarReady()
			end
		end
	else
		self.reportInputBarReady = nil
	end

	function self.onHeightChanged(guiObject)
		if FFlagAppChatPerfTracking then
			self.reportInputBarReady(guiObject.AbsoluteSize.Y)
		end

		self:setState(function(p, _)
			if guiObject.AbsoluteSize.Y ~= p.inputBarHeight then
				return { inputBarHeight = guiObject.AbsoluteSize.Y }
			end

			return {}
		end)
	end

	self.lastTypingRequest = 0
	function self.chatInputTextChanged()
		if self.props.conversation and self.props.conversation.source == "friends" then
			return
		end

		local now = tick()
		if now - self.lastTypingRequest >= 3 then
			self.lastTypingRequest = now
			self.props.postTypingStatus(self.props.conversationId, true)
		end
	end

	self.exitTypeForAnalytics = ConversationExitType.Default

	function self.fireAnalyticsEventOnUnmount()
		self.props.onConversationUnmount(self.exitTypeForAnalytics)

		self.exitTypeForAnalytics = ConversationExitType.Default
	end

	function self.closeKeyboard()
		if self.inputBoxRef:getValue() then
			self.inputBoxRef:getValue():ReleaseFocus()
		end
	end

	function self.closeReplying()
		GetReplyingToStore(false).clear()
	end
	function self.onPointerInput()
		GlobalLongPressSignal.dismiss()
		self.closeKeyboard()
	end

	function self.onSizeChange()
		self.updateKeyboardOffset()
	end

	function self.calculateScrollOffset(scrollingFrame)
		local y = scrollingFrame.CanvasPosition.Y
		local y2 = scrollingFrame.AbsoluteCanvasSize.Y
		local y3 = scrollingFrame.AbsoluteWindowSize.Y
		return y2 - y - y3
	end

	function self.setBannerHeight(conversationBannerHeight)
		self:setState({ conversationBannerHeight = conversationBannerHeight })
	end

	function self.setBottomModalHeight(bottomModalHeight)
		self:setState({ bottomModalHeight = bottomModalHeight })
	end

	function self.onMessageListSizeChange(guiObject)
		self:setState({ messageListHeight = guiObject.AbsoluteSize.Y })
	end
	self.focusNavigationService = FocusNavigationService.new(CoreGui)
end

function ChatConversation:didMount()
	self.isMounted = true
	self.markAsRead(self.props.markConversationAsRead, self.props.conversationId)()
	local value = self.conversationViewRef:getValue()
	local value2 = self.inputBarRef:getValue()
	self.focusNavigationService:registerFocusBehavior(
		value,
		if FFlagAppChatConsoleFocusFixes then FocusBehaviors.default(value2) else FocusBehaviors.mostRecentOrDefault(value2)
	)

	if not self.props.wideMode and self.focusNavigationService.focusedGuiObject:getValue() ~= nil then
		self.focusNavigationService:focusGuiObject(value2)
	end
	if defineFastFlag and self.props.shouldShowChatInputBar then
		IXPService:LogFlagLinkedUserLayerExposure(defineFastString)
	end
	if FFlagAppChatEnableReactions then
		GetEmojiSetsStore(false).getAndFetchEmojiSets()
	end
end

function ChatConversation:willUpdate(p, _)
	if p.chatIsVisible ~= self.props.chatIsVisible and not p.chatIsVisible then
		self.closeKeyboard()
		if FFlagAppChatEnableReactions then
			GetMessageReactionsSheetStore(false).closeSheet()
		end
	end
end

function ChatConversation:didUpdate(data, p)
	if self.props.wideMode and self.props.navigation.getParam("navigatedWithFocus") then
		local value = self.inputBarRef:getValue()
		self.props.navigation.setParams({ navigatedWithFocus = false })
		self.focusNavigationService:focusGuiObject(value)
	end

	if FFlagAppChatConsoleFocusFixes and data.conversationId == self.props.conversationId then
		local replyingToMessageId = data.replyingToMessageId
		local propsReplyingToMessageId = self.props.replyingToMessageId
		if
			propsReplyingToMessageId ~= nil
			and propsReplyingToMessageId ~= replyingToMessageId
			and self.focusNavigationService.focusedGuiObject:getValue() ~= nil
		then
			local value = self.inputBarRef:getValue()
			if value then
				self.focusNavigationService:focusGuiObject(value)
			end
		end
	end

	if data.conversationId ~= self.props.conversationId then
		if FFlagAppChatPerfTracking then
			self.reportInputBarReady(self.state.inputBarHeight)
		end
		if self.inputBoxRef:getValue() then
			self.inputBoxRef:getValue().Text = ""
			self.inputBoxRef:getValue():ReleaseFocus()
		end
		self.closeReplying()

		if FFlagAppChatScrollToLatest then
			local conversationId = data.conversationId
			self:setState(function(p)
				if p.scrolledAwayFromLatestConversationId == conversationId then
					return { scrolledAwayFromLatestConversationId = Roact.None }
				end
				return nil
			end)
		end

		self.markAsRead(self.props.markConversationAsRead, self.props.conversationId, false)()

		if FFlagAppChatEnableReactions then
			GetEmojiSetsStore(false).getAndFetchEmojiSets()
			GetMessageReactionsSheetStore(false).closeSheet()
		end
	end

	if FFlagAppChatPerfTracking and data.shouldShowChatInputBar ~= self.props.shouldShowChatInputBar then
		self.reportInputBarReady(self.state.inputBarHeight)
	end

	local listRef = self.messageListRef and self.messageListRef.current and self.messageListRef.current._listRef
	local nativeScrollRef = listRef and listRef._scrollRef and listRef._scrollRef.getNativeScrollRef()
	local messageListHeightDifference = self.state.messageListHeight - p.messageListHeight
	if listRef and nativeScrollRef and p.messageListHeight ~= 0 and messageListHeightDifference ~= 0 then
		local scrollOffset = self.calculateScrollOffset(nativeScrollRef._nativeRef.current)
		if scrollOffset <= 0 then
			return
		end
		listRef:scrollToOffset({
			offset = scrollOffset + messageListHeightDifference,
		})
	end
end

function ChatConversation:willUnmount()
	self.fireAnalyticsEventOnUnmount()
	self.closeReplying()
	if FFlagAppChatEnableReactions then
		GetMessageReactionsSheetStore(false).closeSheet()
	end
	self.keyboardConnections = {}
	self.isMounted = false
	self.focusNavigationService:teardown()
end

function ChatConversation:render()
	local displayNamesAvailable = #self.props.usersTyping > 0 and self.props.displayNamesAvailable
	local isFriends = if self.props.conversation then self.props.conversation.source == "friends" else false

	local text = "MessageList" .. tostring(self.props.conversationId)

	local onScrolledAwayFromLatestChanged =
		if FFlagAppChatScrollToLatest then self.onScrolledAwayFromLatestChanged else nil

	local scrollToLatestRef = if FFlagAppChatScrollToLatest then self.scrollToLatestRef else nil

	local messageListV2 = if SignalsMigrationConfig.shouldUseViewRecyclerMessageList and self.props.conversationId ~= nil
		then Roact.createElement(require(AppChat.Components.MessageListV2.MessageListV2Container), {
			conversationId = self.props.conversationId,
			itemList = self.props.itemList,
			loadNext = if isFriends then nil else self.loadNext(self.props.getOlderMessages, self.props.conversationId),
			markAsRead = self.markAsRead(self.props.markConversationAsRead, self.props.conversationId),
			closeKeyboard = self.closeKeyboard,
			onDetailsOpened = self.closeKeyboard,
			inputBoxRef = self.inputBoxRef,
			openGameDetailsPage = self.props.openGameDetailsPage,
			openMomentsDeepLink = self.props.openMomentsDeepLink,
			openViewProfile = self.props.openViewProfile,
			viewProfileOnAvatarPressed = self.props.viewProfileOnAvatarPressed,
			wideMode = self.props.wideMode,
			isDebugEnabled = self.props.isDebugEnabled,
			readingMessagesIsEnabled = self.props.readingMessagesIsEnabled,
			isInitialMessageLoading = self.props.isInitialMessageLoading,
			openAtStart = self.props.openMessageListAtStart,
			invalidMessageTypeText = self.props.invalidMessageTypeText,
			messageDefaultNoticeText = self.props.messageDefaultNoticeText,
			messageModeratedNoticeText = self.props.messageModeratedNoticeText,
			messageHiddenNoticeText = self.props.messageHiddenNoticeText,
			unknownUserText = self.props.unknownUserText,
			onScrolledAwayFromLatestChanged = onScrolledAwayFromLatestChanged,
			scrollToLatestRef = scrollToLatestRef,
		})
		else nil

	local scrollToLatestButton = if FFlagAppChatScrollToLatest and self.props.conversationId ~= nil and self.state.scrolledAwayFromLatestConversationId == self.props.conversationId
		then Roact.createElement(ScrollToLatestButton, {
			conversationId = self.props.conversationId,
			messageListVersion = messageListV2 ~= nil and "viewRecycler" or "legacy",
			onActivated = self.onScrollToLatestActivated,
		})
		else nil

	return withRoactChatAnalytics(function(p)
		return withStyle(function(p2)
			return withChatPagePadding(function(p3)
				local udim
				if self.isMoreMenuEnabled() then
					udim = UDim.new(0, math.max(p3.right - 6, 0))
					if self.props.shouldDisableChatInputBar then
						udim = UDim.new(0, p3.right)
					end
				end

				return Roact.createElement("TextButton", {
					AutoButtonColor = false,
					BackgroundColor3 = p2.Theme.BackgroundDefault.Color,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 1, 0),
					Text = "",
					Transparency = p2.Tokens.Color.None.Transparency,
					[Roact.Event.TouchTap] = self.onPointerInput,
					[Roact.Event.MouseButton1Down] = self.onPointerInput,
					[Roact.Ref] = self.conversationViewRef,
					Selectable = false,
				}, {
					KeyboardOffsetEventHandler = Roact.createElement(KeyboardOffsetEventHandler, {
						onKeyboardOffsetChanged = self.onKeyboardOffsetChanged,
						parentViewRef = self.conversationViewRef,
					}),

					MessageReactionsSheet =
						if FFlagAppChatEnableReactions then Roact.createElement(MessageReactionsSheet) else nil,

					MessageReactionPicker = if FFlagAppChatEnableReactions
						then Roact.createElement(MessageReactionPicker, {
							messageAreaRef = self.messageAreaRef,
						})
						else nil,

					Layout = Roact.createElement("UIListLayout", {
						HorizontalAlignment = if self.isMoreMenuEnabled() then nil else Enum.HorizontalAlignment.Right,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					ConversationTopModal = Roact.createElement(ConversationTopModalContainer, {
						conversationId = self.props.conversationId,
						setModalHeight = self.setBannerHeight,
						layoutOrder = 1,
					}),
					MessageListFrame = Roact.createElement("Frame", {
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						LayoutOrder = 2,
						[Roact.Change.AbsoluteSize] = self.onMessageListSizeChange,
						[Roact.Ref] = if FFlagAppChatEnableReactions then self.messageAreaRef else nil,
						Size = UDim2.new(
							1,
							0,
							1,
							-self.state.inputBarHeight
								- self.state.keyboardOffset
								- self.state.conversationBannerHeight
								- self.state.bottomModalHeight
						),
					}, {
						MessageListV2 = messageListV2,
						[text] = messageListV2 == nil and Roact.createElement(MessageList, {
							Size = UDim2.new(1, 0, 1, 0),
							bottomMargin = 28,

							conversationId = self.props.conversationId,
							isDebugEnabled = self.props.isDebugEnabled,
							itemList = self.props.itemList,
							loadNext = if isFriends
								then nil
								else self.loadNext(self.props.getOlderMessages, self.props.conversationId),
							localUserId = self.props.localUserId,
							markAsRead = self.markAsRead(
								self.props.markConversationAsRead,
								self.props.conversationId
							),
							messageListRef = self.messageListRef,
							openViewProfile = self.props.openViewProfile,
							onDetailsOpened = self.closeKeyboard,
							closeKeyboard = self.closeKeyboard,
							inputBoxRef = self.inputBoxRef,
							wideMode = self.props.wideMode,
							viewProfileOnAvatarPressed = self.props.viewProfileOnAvatarPressed,
							readingMessagesIsEnabled = self.props.readingMessagesIsEnabled,

							invalidMessageTypeText = self.props.invalidMessageTypeText,
							messageDefaultNoticeText = self.props.messageDefaultNoticeText,
							messageModeratedNoticeText = self.props.messageModeratedNoticeText,
							messageHiddenNoticeText = self.props.messageHiddenNoticeText,
							unknownUserText = self.props.unknownUserText,
							openGameDetailsPage = self.props.openGameDetailsPage,
							openMomentsDeepLink = self.props.openMomentsDeepLink,
							scrollToTopOnInitialOsaLoad = self.props.scrollToTopOnInitialOsaLoad,
							isInitialMessageLoading = self.props.isInitialMessageLoading,
							onScrolledAwayFromLatestChanged = onScrolledAwayFromLatestChanged,
							scrollToLatestRef = scrollToLatestRef,
						}),
						ScrollToLatestButton = scrollToLatestButton,
						UserTypingIndicator = displayNamesAvailable and Roact.createElement(UserTypingIndicator, {
							AnchorPoint = Vector2.new(0, 1),
							Position = UDim2.new(0, 0, 1, 0),
							ZIndex = 2,
							height = 28,

							usersTyping = self.props.usersTyping,
							oneUserTyping = self.props.oneUserTyping,
							twoUsersTyping = self.props.twoUsersTyping,
							severalUsersTyping = self.props.severalUsersTyping,
						}),
					}),

					ReplyAndInputContainer = React.createElement(Foundation.View, {
						LayoutOrder = 3,
						tag = {
							["col size-full-0 auto-y gap-medium padding-y-medium"] = true,
							["bg-surface-100"] = self.props.replyingToMessageId ~= nil,
						},
						onAbsoluteSizeChanged = self.onHeightChanged,
						padding = {
							left = UDim.new(0, p3.left),
							right = udim,
						},
					}, {
						SmartSuggestionsChipRow = if FFlagAppChatSmartSuggestions
							then React.createElement(SmartSuggestionsChipRowContainer, {
								LayoutOrder = 0,
								conversationId = self.props.conversationId,
								sendMessage = self.props.sendMessage,
								sendGameLinkChatMessage = self.props.sendGameLinkChatMessage,
							})
							else nil,

						ReplyComposeBar = if self.props.replyingToMessageId
							then Roact.createElement(ReplyComposeBarContainer, {
								LayoutOrder = 1,
								close = self.closeReplying,
								inputBoxRef = self.inputBoxRef,
							})
							else nil,

						Divider = if self.isMoreMenuEnabled() and not self.props.shouldShowChatInputBar and not self.props.shouldHideMoreMenuButton
							then React.createElement(Foundation.View, {
								LayoutOrder = 4,
								tag = "size-full-0 auto-y stroke-standard stroke-default",
							})
							else nil,

						ActionInputContainer = if self.isMoreMenuEnabled()
							then React.createElement(
								Foundation.View,
								{ LayoutOrder = 2, tag = "size-full-0 row gap-small auto-y align-y-center" },
								{
									MoreMenu = if not self.props.shouldHideMoreMenuButton
										then Roact.createElement(ChatConversationMoreMenu, {
											conversation = self.props.conversation,
											conversationId = self.props.conversationId,
											navigateToSquadLobby = self.props.navigateToSquadLobby,
											layoutOrder = 1,
											showButtonText = not self.props.shouldShowChatInputBar,
											tooltipText = self.state.tooltipText,
										})
										else nil,

									ChatInputBar = if self.props.shouldShowChatInputBar
										then Roact.createElement(v, {
											LayoutOrder = 2,

											onFocusLost = self.clearKeyboardOffset,
											conversationId = self.props.conversationId,
											inputBoxRef = self.inputBoxRef,
											inputBarRef = self.inputBarRef,
											localUserId = self.props.localUserId,
											messageListRef = self.messageListRef,
											onSendChat = self.onSendChat(
												self.props.sendMessage,
												self.props.conversationId,
												self.props.markConversationAsRead,
												p,
												self.props.conversation,
												self.props.createFriendConversation,
												self.props.navigateToChatConversation,
												self.props.telemetry
											),
											onSendBtnClicked = self.onSendBtnClicked(self.props.telemetry),
											onTextChanged = self.chatInputTextChanged,
											placeholderText = self.props.chatInputPlaceholder,
											isDisabled = self.props.shouldDisableChatInputBar,
											inputBarDisabledText = self.props.inputBarDisabledText,
											disabledEndTimestampDisplay = self.props.inputBarDisabledEndTimestampDisplay,
											onDisabledInputBarActivated = self.props.onDisabledInputBarActivated,
											moreMenuEnabled = self.isMoreMenuEnabled(),
										})
										else nil,
								}
							)
							else nil,

						ChatInputBar = if not self.isMoreMenuEnabled() and self.props.shouldShowChatInputBar
							then Roact.createElement(v, {
								LayoutOrder = 4,

								onFocusLost = self.clearKeyboardOffset,
								conversationId = self.props.conversationId,
								inputBoxRef = self.inputBoxRef,
								inputBarRef = self.inputBarRef,
								localUserId = self.props.localUserId,
								messageListRef = self.messageListRef,
								onSendChat = self.onSendChat(
									self.props.sendMessage,
									self.props.conversationId,
									self.props.markConversationAsRead,
									p,
									self.props.conversation,
									self.props.createFriendConversation,
									self.props.navigateToChatConversation,
									self.props.telemetry
								),
								onSendBtnClicked = self.onSendBtnClicked(self.props.telemetry),
								onTextChanged = self.chatInputTextChanged,
								placeholderText = self.props.chatInputPlaceholder,
								isDisabled = self.props.shouldDisableChatInputBar,
								inputBarDisabledText = self.props.inputBarDisabledText,
								disabledEndTimestampDisplay = self.props.inputBarDisabledEndTimestampDisplay,
								onDisabledInputBarActivated = self.props.onDisabledInputBarActivated,
								moreMenuEnabled = self.isMoreMenuEnabled(),
							})
							else nil,
					}),

					BottomModal = React.createElement(ConversationBottomModalContainer, {
						conversationId = self.props.conversationId,
						layoutOrder = 5,
						onHeightChanged = self.setBottomModalHeight,
						legacyBottomModalText = self.props.bottomModalText,
						shouldShowLegacyBottomModal = self.props.shouldShowLegacyBottomModal,
						shouldShowChatInputBar = self.props.shouldShowChatInputBar,
					}),
				})
			end)
		end)
	end)
end

return connectTelemetry(ChatConversationTelemetryLayer.Context)(RoactNavigation.withNavigation(ChatConversation))