local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)
local BidirectionalFlatList = require(parent.VirtualizedList).BidirectionalFlatList
local Promise = require(parent.Promise)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationService = ReactFocusNavigation.FocusNavigationService
local CoreGui = ReactFocusNavigation.EngineInterface.CoreGui

local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local FFlagAppChatScrollToLatest = require(AppChat.Flags.FFlagAppChatScrollToLatest)
local createScrollIntervalTracker = require(AppChat.Telemetry.createScrollIntervalTracker)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)

local MessageModel = require(AppChat.Models.MessageModel)
local EnumMessageTypes = require(AppChat.Components.ChatConversation.EnumMessageTypes)
local ModelsMessageModel = require(AppChat.Models.MessageModel)
local getLastMessageWithFilter = require(script.Parent.Utils.getLastMessageWithFilter)
local isScrolledAwayFromLatest = require(script.Parent.ScrollToLatest.isScrolledAwayFromLatest)

local ChatMessage = require(script.Parent.ChatMessage)
local SystemMessage = require(script.Parent.SystemMessage)
local SystemMessageContainer = require(script.Parent.SystemMessageContainer)
local CustomMessageEntryContainer = require(script.Parent.CustomMessageEntryContainer)

local GetFFlagEnableSocialCards = require(parent.SharedFlags).GetFFlagEnableSocialCards
local FFlagAppChatRefreshHistoryOnPush = require(parent.SharedFlags).FFlagAppChatRefreshHistoryOnPush

local GetConversationMessageListStore =
	if FFlagAppChatRefreshHistoryOnPush then require(AppChat.Stores.GetConversationMessageListStore) else nil

local FFlagChatTranslationReadsUserGameSettings = require(parent.SharedFlags).FFlagChatTranslationReadsUserGameSettings
local FIntAppChatMessageInitialFetchMinMessages = require(AppChat.Flags.FIntAppChatMessageInitialFetchMinMessages)
local FIntAppChatInitialMessageFetchLimit = require(AppChat.Flags.FIntAppChatInitialMessageFetchLimit)
local FFlagAppChatGuardOsaScrollToIndex = require(AppChat.Flags.FFlagAppChatGuardOsaScrollToIndex)
local FIntAppChatOsaAutoScrollDelayMs = require(AppChat.Flags.FIntAppChatOsaAutoScrollDelayMs)

local FFlagAppChatConversationLoadingSkeleton = require(AppChat.Flags.FFlagAppChatConversationLoadingSkeleton)

local ConversationMessageSkeletonList =
	if FFlagAppChatConversationLoadingSkeleton then require(script.Parent.ConversationMessageSkeletonList) else nil

local FFlagAppChatEnableAutotranslation = require(AppChat.Flags.FFlagAppChatEnableAutotranslation)

local FFlagAppChatAutotranslationRespectsExperienceChatSetting = require(AppChat.Flags.FFlagAppChatAutotranslationRespectsExperienceChatSetting)

local windowSize = game:DefineFastInt("AppChatPerfChatConversationPaginationWindowSize", 2)

local defineFastInt = game:DefineFastInt("AppChatPerfChatConversationPaginationInitialRender", 10)

local onStartReachedThreshold = game:DefineFastInt("AppChatPerfChatConversationPaginationOnStartReached", 64)

local onEndReachedThreshold = game:DefineFastInt("AppChatPerfChatConversationPaginationOnEndReached", 100)

local function isIncomingChatMessage(p)
	return p.isIncoming and (p.messageType == EnumMessageTypes.PlainText or p.messageType == EnumMessageTypes.Link)
end

local MessageList = Roact.PureComponent:extend("MessageList")
MessageList.defaultProps = {
	Size = UDim2.new(1, 0, 1, 0),
	autoScrollMaxIndex = 3,
	bottomMargin = 10,
	conversationId = nil,
	initialFocusIndex = 1,
	isDebugEnabled = false,

	itemList = {},
	loadNext = function() end,
	markAsRead = function() end,
	messageListRef = nil,
	onDetailsOpened = function() end,
	openGameDetailsPage = function(_, _) end,
	openViewProfile = nil,
	wideMode = false,
	viewProfileOnAvatarPressed = true,
	closeKeyboard = function() end,
	inputBoxRef = nil,
	invalidMessageTypeText = "PLACEHOLDER This message could not be displayed",
	messageDefaultNoticeText = "PLACEHOLDER Not everyone in this chat can see your message.",
	messageModeratedNoticeText = "PLACEHOLDER Your message was moderated and not sent.",
	unknownUserText = "PLACEHOLDER unknown user",
	scrollToTopOnInitialOsaLoad = false,
}

local function compareItemData(item, firstItem): boolean -- 2 equivalent calls inferred from this helper
	if item == nil or firstItem == nil then
		return false
	end

	return item.stable_key ~= nil and item.stable_key == firstItem.stable_key
		or item.messageId ~= nil and item.messageId == firstItem.messageId
end

function MessageList:init()
	self.state = {
		width = 0,
		startIndex = 1,
		firstItem = self.props.itemList[1],
	}

	self.focusIndex = self.props.initialFocusIndex

	if FFlagAppChatPerfTracking then
		self._scrollIntervalTracker = nil
	end

	function self.isValidMessageAndSenderType(messageType, senderType): boolean
		if senderType == MessageModel.SenderTypes.System then
			return messageType == EnumMessageTypes.System
		elseif senderType == MessageModel.SenderTypes.User then
			return messageType == EnumMessageTypes.PlainText or messageType == EnumMessageTypes.Link
		elseif messageType == EnumMessageTypes.Custom then
			return true
		end
		return false
	end

	self.ref = self.props.messageListRef or Roact.createRef()

	local chatTranslationEnabled = if FFlagAppChatAutotranslationRespectsExperienceChatSetting
		then (if FFlagChatTranslationReadsUserGameSettings then UserSettings().GameSettings.ChatTranslationEnabled else game:GetService("TextChatService").ChatTranslationEnabled)
		else false

	self.lastIncomingChatMessageId = nil
	if self.props.itemList then
		self.lastIncomingChatMessageId = getLastMessageWithFilter(self.props.itemList, isIncomingChatMessage)
	end

	function self.renderItem(props)
		local validMessageAndSenderType = self.isValidMessageAndSenderType(props.messageType, props.senderType)
		if validMessageAndSenderType then
			local debugElement = self.props.isDebugEnabled
				and Roact.createElement("StringValue", { Value = tostring(props.messageId) })

			if props.messageType == EnumMessageTypes.Custom then
				return Roact.createElement(CustomMessageEntryContainer, {
					openViewProfile = self.props.openViewProfile,
					customEntryType = props.customEntryType,
					conversationId = self.props.conversationId,
				})
			elseif props.messageType == EnumMessageTypes.System then
				return Roact.createElement(SystemMessageContainer, {
					cards = if GetFFlagEnableSocialCards() then props.cards else nil,
					text = props.content,
					parentWidth = self.state.width,
					sent = props.sent,
					showDateTime = props.showDateTime,
					messageId = props.messageId,
					senderTargetId = if GetFFlagEnableSocialCards() then props.senderTargetId else nil,
					conversationId = self.props.conversationId,

					debugElement = debugElement,
				})
			end

			local additionalProps = props.additionalProps
			if additionalProps then
				additionalProps.onDetailsOpened = self.props.onDetailsOpened
			end

			if not additionalProps then
				additionalProps = {}
			end
			additionalProps.openGameDetailsPage = self.props.openGameDetailsPage
			additionalProps.openMomentsDeepLink = self.props.openMomentsDeepLink
			additionalProps.shareLink = props.shareLink
			local contentToDisplay
			if FFlagAppChatEnableAutotranslation then
				if FFlagAppChatAutotranslationRespectsExperienceChatSetting then
					contentToDisplay = if chatTranslationEnabled then props.contentToDisplay else nil
				else
					contentToDisplay = props.contentToDisplay
				end
			end
			return Roact.createElement(ChatMessage, {
				additionalProps = additionalProps,
				content = props.content,
				debugElement = debugElement,
				failed = props.failed,
				filteredForReceivers = props.filteredForReceivers,
				isIncoming = props.isIncoming,
				isNewSender = props.isNewSender,
				isSending = props.isSending,
				isUnfiltered = props.moderationType == ModelsMessageModel.ModerationTypes.TrustedComms,
				isLastMessageInMessageGroup = props.isLastMessageInMessageGroup,
				isLastIncomingChatMessage = props.messageId == self.lastIncomingChatMessageId,
				messageDefaultNoticeText = self.props.messageDefaultNoticeText,
				conversationId = self.props.conversationId,
				messageId = props.messageId,
				messageModeratedNoticeText = self.props.messageModeratedNoticeText,
				messageHiddenNoticeText = self.props.messageHiddenNoticeText,
				messageType = props.messageType,
				moderated = props.moderated,
				openViewProfile = self.props.openViewProfile,
				parentWidth = self.state.width,
				readingMessagesIsEnabled = true,
				senderUserId = props.senderTargetId,
				sent = props.sent,
				showDateTime = props.showDateTime,
				showDisplayName = props.showDisplayName,
				shouldShowName = props.sender.shouldShowName,
				thumbnail = props.sender.thumbnail,
				wideMode = self.props.wideMode,
				unknownUserText = self.props.unknownUserText,
				viewProfileOnAvatarPressed = self.props.viewProfileOnAvatarPressed,
				closeKeyboard = self.props.closeKeyboard,
				inputBoxRef = self.props.inputBoxRef,
				repliesTo = props.repliesTo,
				visibility = props.visibility,
				translatedText = contentToDisplay,
			})
		end
		return Roact.createElement(SystemMessage, { Text = self.props.invalidMessageTypeText })
	end

	function self.updateWidth(guiObject)
		if guiObject.AbsoluteSize.X ~= self.state.width then
			self:setState({ width = guiObject.AbsoluteSize.X })
		end
	end

	function self.changeFocus(p)
		self.isNearBottom = p.anchorIndex <= self.props.autoScrollMaxIndex + 1

		local focusIndex = if self.isNearBottom then 1 else p.anchorIndex + 1

		self.focusIndex = focusIndex

		if p.anchorIndex == 1 and not self.props.itemList[1].read then
			self.props.markAsRead()
		end
	end

	function self.identifier(p)
		return p.messageId .. "|" .. (p.position or "")
	end

	function self.getScrollRef()
		if self.ref.current == nil then
			return nil
		end

		local nativeScrollRef = self.ref.current._listRef._scrollRef.getNativeScrollRef()
		if nativeScrollRef == nil then
			return nil
		end

		return nativeScrollRef._nativeRef.current
	end

	function self.calculateScrollOffset(scrollingFrame)
		local y = scrollingFrame.CanvasPosition.Y
		local y2 = scrollingFrame.AbsoluteCanvasSize.Y
		local y3 = scrollingFrame.AbsoluteWindowSize.Y
		return y2 - y - y3
	end

	self.wasScrolledAwayFromLatest = false
	function self.setScrolledAwayFromLatest(wasScrolledAwayFromLatest: boolean)
		local onScrolledAwayFromLatestChanged = self.props.onScrolledAwayFromLatestChanged
		if onScrolledAwayFromLatestChanged ~= nil and wasScrolledAwayFromLatest ~= self.wasScrolledAwayFromLatest then
			self.wasScrolledAwayFromLatest = wasScrolledAwayFromLatest
			onScrolledAwayFromLatestChanged(wasScrolledAwayFromLatest)
		end
	end
	function self.reportScrolledAwayFromLatest(scrollRef)
		self.setScrolledAwayFromLatest(
			isScrolledAwayFromLatest(self.calculateScrollOffset(scrollRef), scrollRef.AbsoluteWindowSize.Y)
		)
	end

	self.scrolledAwayConnections = nil
	function self.disconnectScrolledAwayListener()
		if self.scrolledAwayConnections == nil then
			return
		end
		for _, scrolledAwayConnection in self.scrolledAwayConnections do
			scrolledAwayConnection:Disconnect()
		end
		self.scrolledAwayConnections = nil
	end
	function self.connectScrolledAwayListener()
		if self.props.onScrolledAwayFromLatestChanged == nil then
			return
		end
		local scrollRef = self.getScrollRef()

		if scrollRef == nil then
			self.disconnectScrolledAwayListener()
			self.setScrolledAwayFromLatest(false)
			return
		end
		if self.scrolledAwayConnections ~= nil then
			return
		end
		local scrolledAwayConnections = {}
		self.scrolledAwayConnections = scrolledAwayConnections

		local debounce = false
		local function report() -- 1 equivalent call inferred from this helper
			if debounce then
				return
			end
			debounce = true
			task.defer(function()
				debounce = false
				if self.scrolledAwayConnections == scrolledAwayConnections then
					self.reportScrolledAwayFromLatest(scrollRef)
				end
			end)
		end

		for _, propertyName in { "CanvasPosition", "AbsoluteCanvasSize", "AbsoluteWindowSize" } do
			table.insert(scrolledAwayConnections, scrollRef:GetPropertyChangedSignal(propertyName):Connect(report))
		end
		report() -- inferred equivalent call
	end

	function self.scrollToLatest()
		local listRef = self.ref.current and self.ref.current._listRef
		if listRef then
			listRef:scrollToOffset({ offset = 0, animated = false })
		end
	end

	function self.onScroll(p)
		if FFlagAppChatPerfTracking then
			if self._scrollIntervalTracker == nil then
				local scrollRef = self.getScrollRef()
				if scrollRef ~= nil then
					self._scrollIntervalTracker = createScrollIntervalTracker(
						AppChatPerfTracker.Events.ScrollMessageList,
						scrollRef,
						{ conversationId = self.props.conversationId }
					)
				end
			end
			if self._scrollIntervalTracker then
				self._scrollIntervalTracker.onScrollTick()
			end
		end

		local scrollOffset = self.calculateScrollOffset(p)
		if scrollOffset < 512 then
			self:setState(function(_, p)
				return { firstItem = p.itemList[1] }
			end)
		end

		if scrollOffset < 64 then
			self.props.markAsRead()
		end
		self.isNearBottom = scrollOffset < 64

		if FFlagAppChatScrollToLatest then
			self.connectScrolledAwayListener()
		end
	end

	function self.onScrollToIndexFailed()
		local current = self.ref.current
		if current ~= nil then
			current:scrollToEnd({ animated = false })
		end
	end

	self.initialFetchesAttempted = 0
	self.focusNavigationService = FocusNavigationService.new(CoreGui)
end

function MessageList.getDerivedStateFromProps(props, p)
	if p.firstItem == nil then
		return { startIndex = 1 }
	end

	local startIndex = 1

	while startIndex <= #props.itemList and not compareItemData(props.itemList[startIndex], p.firstItem) do -- inferred equivalent call
		startIndex += 1
	end

	if startIndex > #props.itemList then
		return { startIndex = 1 }
	end

	return { startIndex = startIndex }
end

function MessageList:didUpdate(data, _)
	if FFlagAppChatPerfTracking and #self.props.itemList > #data.itemList then
		AppChatPerfTracker.finish(AppChatPerfTracker.Events.PaginationMessageList, {
			conversationId = self.props.conversationId,
		})
	end

	if self.props.itemList and #self.props.itemList == 0 and data.itemList and #data.itemList > 0 then
		self.initialFetchesAttempted = 0
	end

	if
		self.props.itemList
		and self.props.itemList ~= data.itemList
		and self.initialFetchesAttempted < FIntAppChatInitialMessageFetchLimit
		and #self.props.itemList < FIntAppChatMessageInitialFetchMinMessages
		and self.props.loadNext
	then
		self.initialFetchesAttempted += 1
		self.props.loadNext()
	end

	if data.conversationId ~= self.props.conversationId then
		self.isNearBottom = true
	end

	local scrollRef = self.getScrollRef()
	local scrollOffset = if scrollRef ~= nil then self.calculateScrollOffset(scrollRef) else 0

	if scrollOffset < 64 then
		self.isNearBottom = true

		if #self.props.itemList > 0 then
			self.props.markAsRead()
		end
	end

	if
		data.readingMessagesIsEnabled ~= self.props.readingMessagesIsEnabled
		and self.props.readingMessagesIsEnabled
		and self.isNearBottom
	then
		self.props.markAsRead()
	end

	if self.props.scrollToTopOnInitialOsaLoad and not data.scrollToTopOnInitialOsaLoad and #self.props.itemList > 0 then
		local current = self.ref and self.ref.current

		if current and current.scrollToEnd then
			task.delay(FIntAppChatOsaAutoScrollDelayMs / 1000, function()
				if FFlagAppChatGuardOsaScrollToIndex then
					local refCurrent = self.ref.current
					local index = #self:getRenderedItemList()
					if refCurrent ~= nil and index > 0 then
						refCurrent:scrollToIndex({ index = index, animated = false })
					end
					return
				end
				current:scrollToIndex({ index = #self.props.itemList, animated = false })
			end)
		end
	end
	if self.props.itemList and not self.lastIncomingChatMessageId then
		self.lastIncomingChatMessageId = getLastMessageWithFilter(self.props.itemList, isIncomingChatMessage)
	end

	if FFlagAppChatScrollToLatest then
		self.connectScrolledAwayListener()
	end
end

function MessageList:didMount()
	if #self.props.itemList < FIntAppChatMessageInitialFetchMinMessages and self.props.loadNext then
		self.props.loadNext()
	end
	self.isNearBottom = true
	local scrollRef = self.getScrollRef()
	if scrollRef ~= nil then
		scrollRef.Selectable = false
	end
	if FFlagAppChatScrollToLatest then
		if self.props.scrollToLatestRef then
			self.props.scrollToLatestRef.current = self.scrollToLatest
		end
		self.connectScrolledAwayListener()
	end
end

function MessageList:willUnmount()
	if FFlagAppChatPerfTracking and self._scrollIntervalTracker then
		self._scrollIntervalTracker.cleanup()
	end
	if FFlagAppChatScrollToLatest then
		local scrollToLatestRef = self.props.scrollToLatestRef
		if scrollToLatestRef and scrollToLatestRef.current == self.scrollToLatest then
			scrollToLatestRef.current = nil
		end
		self.disconnectScrolledAwayListener()
	end
	self.focusNavigationService:teardown()
end

function MessageList:getRenderedItemList()
	local itemList = {}
	local startIndex = self.state.startIndex
	if startIndex ~= 1 then
		local scrollRef = self.getScrollRef()
		local scrollOffset = if scrollRef ~= nil then self.calculateScrollOffset(scrollRef) else 0

		if scrollOffset < 128 then
			startIndex = 1
		end
	end

	if startIndex == 1 or compareItemData(self.props.itemList[1], self.state.firstItem) then -- inferred equivalent call
		itemList = self.props.itemList
	else
		table.move(self.props.itemList, startIndex, #self.props.itemList, 1, itemList)
	end
	return itemList
end

function MessageList:renderScrollingFrame()
	local renderedItemList = self:getRenderedItemList()

	return Roact.createElement(BidirectionalFlatList, {
		data = renderedItemList,
		renderItem = function(p)
			return self.renderItem(p.item)
		end,
		inverted = true,
		Size = self.props.Size,
		style = {
			BackgroundTransparency = 1,
			ScrollBarThickness = 0,
			Name = "MessageList",
		},

		contentContainerStyle = { BackgroundTransparency = 1 },
		keyExtractor = function(p, p2)
			return p.stable_key or p.messageId or p2
		end,

		windowSize = windowSize,
		initialNumToRender = if self.props.scrollToTopOnInitialOsaLoad then #renderedItemList else defineFastInt,

		onScroll = self.onScroll,
		onScrollToIndexFailed = if FFlagAppChatGuardOsaScrollToIndex then self.onScrollToIndexFailed else nil,
		onEndReached = function()
			if FFlagAppChatRefreshHistoryOnPush then
				local result = GetConversationMessageListStore(false).resumePushHistory(self.props.conversationId)
				if result then
					return result
				end
			end
			if FFlagAppChatPerfTracking then
				AppChatPerfTracker.start(AppChatPerfTracker.Events.PaginationMessageList, {
					conversationId = self.props.conversationId,
				})
			end
			self.props.loadNext()
			return Promise.resolve()
		end,
		onEndReachedThreshold = onEndReachedThreshold,
		onStartReachedThreshold = onStartReachedThreshold,
		compareItemData = compareItemData,
		scrollEventThrottle = self.props.scrollEventThrottle or 75,
		[Roact.Ref] = self.ref,
		autoscrollToTopThreshold = 33,
		enableAutoscrollToTop = true,

		ListHeaderComponent = function()
			return Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 10),
			})
		end,
		showDefaultLoadingIndicators = false,
		onContentSizeChange = function(width: number, _: number)
			self:setState({ width = width })
		end,
		optimizeInvertedCanvasResize = true,
		UNSTABLE_forceSiblingLayoutUpdate = true,
	})
end

function MessageList:renderEmptyMessageList()
	return Roact.createElement("Frame", {
		Size = self.props.Size,
		BackgroundTransparency = 1,
	})
end

function MessageList:render()
	if FFlagAppChatConversationLoadingSkeleton and self.props.isInitialMessageLoading then
		return Roact.createElement(ConversationMessageSkeletonList, { size = self.props.Size })
	end
	return if #self.props.itemList ~= 0 then self:renderScrollingFrame() else self:renderEmptyMessageList()
end

return MessageList