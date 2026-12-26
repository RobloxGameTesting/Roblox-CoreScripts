local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local ViewRecycler = require(parent.ViewRecycler)

local EnumMessageTypes = require(AppChat.Components.ChatConversation.EnumMessageTypes)
local isScrolledAwayFromLatest = require(AppChat.Components.ChatConversation.ScrollToLatest.isScrolledAwayFromLatest)
local GetConversationMessageViewModelStore = require(AppChat.Stores.GetConversationMessageViewModelStore)
local ListItems = require(script.Parent.ListItems)
local MessageListContext = require(script.Parent.MessageListContext)
local MessageRowTypes = require(script.Parent.MessageRowTypes)
local useDelayedScrollToStart = require(script.Parent.useDelayedScrollToStart)
local useInitialScrollAlignment = require(script.Parent.useInitialScrollAlignment)
local useMessageListLayout = require(script.Parent.useMessageListLayout)
local useViewportResizeCompensation = require(script.Parent.useViewportResizeCompensation)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)
local createScrollIntervalTracker = require(AppChat.Telemetry.createScrollIntervalTracker)

local FFlagAppChatConversationLoadingSkeleton = require(AppChat.Flags.FFlagAppChatConversationLoadingSkeleton)
local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local FFlagAppChatScrollToLatest = require(AppChat.Flags.FFlagAppChatScrollToLatest)
local FFlagAppChatRefreshHistoryOnPush = require(parent.SharedFlags).FFlagAppChatRefreshHistoryOnPush
local FIntAppChatInitialMessageFetchLimit = require(AppChat.Flags.FIntAppChatInitialMessageFetchLimit)
local FFlagAppChatMessageListV2ScrollToStartOnOpen = require(AppChat.Flags.FFlagAppChatMessageListV2ScrollToStartOnOpen)
local FFlagAppChatMessageListV2StableRowCallbacks = require(AppChat.Flags.FFlagAppChatMessageListV2StableRowCallbacks)
local FFlagAppChatMessageListV2ScrollParity = require(AppChat.Flags.FFlagAppChatMessageListV2ScrollParity)
local FFlagAppChatMessageListV2FollowIncoming = require(AppChat.Flags.FFlagAppChatMessageListV2FollowIncoming)
local FFlagAppChatMessageListV2ShowBeforeMeasured = require(AppChat.Flags.FFlagAppChatMessageListV2ShowBeforeMeasured)
local FIntAppChatMessageListV2OverscanRows = require(AppChat.Flags.FIntAppChatMessageListV2OverscanRows)

local FIntAppChatMessageListV2StartReachedViewports = require(AppChat.Flags.FIntAppChatMessageListV2StartReachedViewports)
local FIntAppChatMessageInitialFetchMinMessages = require(AppChat.Flags.FIntAppChatMessageInitialFetchMinMessages)

local startReachedThreshold = { viewportFraction = math.max(0, FIntAppChatMessageListV2StartReachedViewports) }

local function noop() end

local function isIncomingChatMessage(item): boolean -- 1 equivalent call inferred from this helper
	return item.isIncoming == true
		and (item.messageType == EnumMessageTypes.PlainText or item.messageType == EnumMessageTypes.Link)
end

local function findNewestIncomingChatMessageId(list) -- 1 equivalent call inferred from this helper
	for i = #list, 1, -1 do
		if isIncomingChatMessage(list[i]) then -- inferred equivalent call
			return list[i].messageId
		end
	end
	return nil
end

local function useStableRowCallbacks(ref, hasOpenMomentsDeepLink: boolean)
	local result = React.useMemo(function()
		local function forward(key: string) -- 5 equivalent calls inferred from this helper
			return function(...)
				local fn = ref.current[key]
				if fn ~= nil then
					return fn(...)
				end
				return nil
			end
		end
		return {
			closeKeyboard = forward("closeKeyboard"), -- inferred equivalent call
			onDetailsOpened = forward("onDetailsOpened"), -- inferred equivalent call
			openGameDetailsPage = forward("openGameDetailsPage"), -- inferred equivalent call
			openMomentsDeepLink = forward("openMomentsDeepLink"), -- inferred equivalent call
			openViewProfile = forward("openViewProfile"), -- inferred equivalent call
		}
	end, {})
	return {
		closeKeyboard = result.closeKeyboard,
		onDetailsOpened = result.onDetailsOpened,
		openGameDetailsPage = result.openGameDetailsPage,
		openMomentsDeepLink = if hasOpenMomentsDeepLink then result.openMomentsDeepLink else nil,
		openViewProfile = result.openViewProfile,
	}
end

local function useMessageListV2ViewModel(current)
	local ref = React.useRef(current)
	ref.current = current
	local conversationId = current.conversationId

	local ref2 = React.useRef(nil)
	local current2 = React.useMemo(function()
		return ListItems.build(current.itemList, ref2.current)
	end, { current.itemList })
	ref2.current = current2
	local items = current2.items
	local current3 = #items

	local ref3 = React.useRef(nil)
	if ref3.current == nil then
		ref3.current = findNewestIncomingChatMessageId(items) -- inferred equivalent call
	end
	local refCurrent = ref3.current

	local ref4 = React.useRef(current3)
	React.useEffect(function()
		if FFlagAppChatPerfTracking and current3 > ref4.current then
			AppChatPerfTracker.finish(AppChatPerfTracker.Events.PaginationMessageList, {
				conversationId = conversationId,
			})
		end
		ref4.current = current3
	end, { current3, conversationId })

	local ref5 = React.useRef(0)

	local item = items[current3]
	local key = if item ~= nil then ListItems.getKey(item) else nil
	local ref6 = React.useRef(key)
	React.useEffect(function()
		local current = ref6.current
		ref6.current = key
		if current ~= nil and key ~= nil and key ~= current and ref5.current < 64 then
			ref.current.markAsRead()
		end
	end, { key })

	local ref7 = React.useRef(nil)

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p): boolean
			local conversationMessageListStore = GetConversationMessageViewModelStore(false).conversationMessageListStore
			local metadata = conversationMessageListStore.getMetadata(conversationId, p)
			return metadata ~= nil and metadata.isLoading == true
		end)
	end, { conversationId })
	local signalState = SignalsReact.useSignalState(computed)
	React.useEffect(function()
		if not signalState then
			ref7.current = nil
		end
	end, { signalState })
	local callback = React.useCallback(function(flag: boolean?)
		local loadNext = ref.current.loadNext
		if loadNext == nil then
			return
		end

		if
			FFlagAppChatRefreshHistoryOnPush
			and flag ~= true
			and GetConversationMessageViewModelStore(false).conversationMessageListStore.resumePushHistory(conversationId)
		then
			return
		end

		local items = ref2.current.items
		local item = items[1]
		local current = `{#items}:{if item ~= nil then ListItems.getKey(item) else ""}`
		if ref7.current == current then
			return
		end
		ref7.current = current
		if FFlagAppChatPerfTracking then
			AppChatPerfTracker.start(AppChatPerfTracker.Events.PaginationMessageList, {
				conversationId = conversationId,
			})
		end
		loadNext()
	end, { conversationId })

	local openAtStart = current.openAtStart == true
	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			local conversationMessageListStore = GetConversationMessageViewModelStore(false).conversationMessageListStore
			local metadata = conversationMessageListStore.getMetadata(conversationId, p)
			if metadata ~= nil and metadata.fetchedOldest == true then
				return nil
			end
			local len = #conversationMessageListStore.getOrderedIds(conversationId, p)
			if not openAtStart and FIntAppChatMessageInitialFetchMinMessages <= len then
				return nil
			end
			return len
		end)
	end, { conversationId, openAtStart })
	local current4 = SignalsReact.useSignalState(computed2)
	local hasLoadNext = current.loadNext ~= nil
	local v = hasLoadNext and current4 ~= nil

	local ref8 = React.useRef(0)

	local ref9 = React.useRef(nil)
	local ref10 = React.useRef(false)
	local state, setState = React.useState(false)
	React.useEffect(function()
		if v and not openAtStart and ref8.current < FIntAppChatInitialMessageFetchLimit then
			ref8.current += 1
			ref9.current = current4
			ref10.current = false
			callback(if FFlagAppChatRefreshHistoryOnPush then true else nil)

			local conversationMessageListStore = GetConversationMessageViewModelStore(false).conversationMessageListStore
			local metadata = conversationMessageListStore.getMetadata(conversationId)
			if metadata == nil or metadata.isLoading ~= true then
				setState(true)
			end
		end
	end, { conversationId, current4, v, openAtStart, callback })
	React.useEffect(function()
		if signalState then
			ref10.current = true
		elseif ref10.current and (current4 == ref9.current or ref8.current >= FIntAppChatInitialMessageFetchLimit) then
			setState(true)
		end
	end, { signalState, current4 })

	local ref11 = React.useRef(nil)
	local ref12 = React.useRef(nil)
	local state2, setState2 = React.useState(nil)

	local viewportResizeCompensation
	if FFlagAppChatMessageListV2ScrollParity then
		viewportResizeCompensation = useViewportResizeCompensation(ref11, state2)
	end

	React.useEffect(function()
		if not FFlagAppChatPerfTracking or state2 == nil then
			return nil
		end
		local scrollIntervalTracker = createScrollIntervalTracker(AppChatPerfTracker.Events.ScrollMessageList, state2, {
			conversationId = conversationId,
		})
		ref12.current = scrollIntervalTracker
		return function()
			scrollIntervalTracker.cleanup()
			ref12.current = nil
		end
	end, { state2, conversationId })

	local ref13 = React.useRef(false)
	local callback2 = React.useCallback(function(p)
		local onScrolledAwayFromLatestChanged = ref.current.onScrolledAwayFromLatestChanged
		if onScrolledAwayFromLatestChanged == nil then
			return
		end
		local scrolledAwayFromLatest = isScrolledAwayFromLatest(p.distanceFromEnd, p.viewportLength)
		if scrolledAwayFromLatest ~= ref13.current then
			ref13.current = scrolledAwayFromLatest
			onScrolledAwayFromLatestChanged(scrolledAwayFromLatest)
		end
	end, {})

	local scrollToLatestRef = current.scrollToLatestRef
	React.useEffect(function()
		if not FFlagAppChatScrollToLatest or scrollToLatestRef == nil then
			return nil
		end
		local function scrollToLatest()
			local current = ref11.current
			if current ~= nil then
				current.scrollToEnd()
			end
		end
		scrollToLatestRef.current = scrollToLatest
		return function()
			if scrollToLatestRef.current == scrollToLatest then
				scrollToLatestRef.current = nil
			end
		end
	end, { scrollToLatestRef })

	local onScrollOffsetChanged = React.useCallback(function()
		if ref12.current ~= nil then
			ref12.current.onScrollTick()
		end
		local current = ref11.current
		if current == nil then
			return
		end
		local scrollState = current.getScrollState()
		local distanceFromEnd = scrollState.distanceFromEnd
		ref5.current = distanceFromEnd
		if viewportResizeCompensation ~= nil then
			viewportResizeCompensation.onScrolled(distanceFromEnd)
		end
		if distanceFromEnd < 64 and #ref2.current.items > 0 then
			ref.current.markAsRead()
		end
		if FFlagAppChatScrollToLatest then
			callback2(scrollState)
		end
	end, { viewportResizeCompensation })

	local callback3 = React.useCallback(function()
		local current = ref11.current
		if current ~= nil then
			callback2(current.getScrollState())
		end
	end, {})
	local onContentLengthChanged = React.useCallback(function()
		if viewportResizeCompensation ~= nil then
			viewportResizeCompensation.onContentLengthChanged()
		end
		callback3()
	end, { viewportResizeCompensation })

	local readingMessagesIsEnabled = current.readingMessagesIsEnabled
	local ref14 = React.useRef(readingMessagesIsEnabled)
	React.useEffect(function()
		local current = ref14.current
		ref14.current = readingMessagesIsEnabled
		if readingMessagesIsEnabled and not current and ref5.current < 64 then
			ref.current.markAsRead()
		end
	end, { readingMessagesIsEnabled })

	local width, setWidth = React.useState(0)
	local onViewportChanged = React.useCallback(function(vector: Vector2)
		setWidth(vector.X)
		if viewportResizeCompensation ~= nil then
			viewportResizeCompensation.onViewportChanged(vector.Y)
		end
		if FFlagAppChatScrollToLatest then
			callback3()
		end
	end, { viewportResizeCompensation })

	local scrollingFrameRef = React.useCallback(function(p)
		if p ~= nil then
			p.Selectable = false
		end
		if viewportResizeCompensation ~= nil then
			viewportResizeCompensation.onScrollingFrameChanged(p)
		end
		setState2(p)
	end, { viewportResizeCompensation })

	local v2 = v and (openAtStart or not state)
	local isInitialMessageLoading = current.isInitialMessageLoading == true or v2

	local ref15 = React.useRef(nil)
	if ref15.current == nil and not isInitialMessageLoading then
		if openAtStart then
			ref15.current = ViewRecycler.ScrollAlignment.Start
		else
			ref15.current = ViewRecycler.ScrollAlignment.End
		end
	end
	local initialScrollAlignment = ref15.current

	local ref16 = React.useRef(current2.byKey)
	local ref17 = React.useRef(false)

	local ref18 = React.useRef(nil)
	local ref19 = React.useRef(nil)
	if FFlagAppChatMessageListV2FollowIncoming and ref19.current ~= current2 then
		ref19.current = current2
		local current5 = ref11.current
		ref18.current = if current5 ~= nil then current5.getScrollState().distanceFromEnd else nil
	end
	React.useEffect(function()
		local current = ref16.current
		ref16.current = current2.byKey
		local refCurrent = ref17.current
		ref17.current = not isInitialMessageLoading
		local item = current2.items[#current2.items]
		local current5 = ref11.current
		if refCurrent and current5 ~= nil and item ~= nil and current[ListItems.getKey(item)] == nil then
			local current6 = ref18.current
			if
				item.isIncoming ~= true
				or FFlagAppChatMessageListV2FollowIncoming and current6 ~= nil and current6 < 33
			then
				current5.scrollToEnd()
			end
		end
	end, { current2, isInitialMessageLoading })

	if FFlagAppChatMessageListV2ScrollToStartOnOpen then
		initialScrollAlignment = useInitialScrollAlignment(openAtStart, isInitialMessageLoading, ref11, state2)
	end

	if FFlagAppChatMessageListV2ScrollParity then
		useDelayedScrollToStart(openAtStart, isInitialMessageLoading, ref11)
	end

	local state3, setState3 = React.useState(false)
	local callback4 = React.useCallback(function()
		setState3(true)
	end, {})
	local layout = useMessageListLayout(if FFlagAppChatMessageListV2ShowBeforeMeasured then nil else callback4)

	local ref20 = React.useRef(false)

	local v3 = FFlagAppChatMessageListV2ShowBeforeMeasured or ref20.current or state3 or current3 == 0
	if not isInitialMessageLoading then
		ref20.current = v3
	end
	local clone = React.useMemo(
		function()
			local clone = table.clone(ViewRecycler.ChatPreset.create({
				startReachedThreshold = startReachedThreshold,
			}))
			clone.initialScrollAlignment = initialScrollAlignment or clone.initialScrollAlignment
			clone.data = {
				items = items,
				getItemKey = ListItems.getKey,
			}
			clone.layout = layout
			clone.axis = ViewRecycler.Axis.Y
			clone.itemType = MessageRowTypes.MessageRowType
			clone.pinnedEndItem = MessageRowTypes.EndSpacerItem
			clone.listRef = ref11
			clone.overscan = FIntAppChatMessageListV2OverscanRows
			clone.onStartReached = if hasLoadNext then callback else nil
			clone.onScrollOffsetChanged = onScrollOffsetChanged
			if viewportResizeCompensation ~= nil then
				clone.onContentLengthChanged = viewportResizeCompensation.onContentLengthChanged
			end
			if FFlagAppChatScrollToLatest then
				clone.onContentLengthChanged = onContentLengthChanged
			end
			clone.onViewportChanged = onViewportChanged
			clone.scrollingFrameRef = scrollingFrameRef
			clone.scrollingFrameProps = {
				Name = "MessageList",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarThickness = 0,
				Visible = v3,
			}
			return clone
		end,
		{
			scrollingFrameRef,
			hasLoadNext,
			initialScrollAlignment,
			v3,
			items,
			layout,
			onContentLengthChanged,
			onScrollOffsetChanged,
			onViewportChanged,
			callback,
			viewportResizeCompensation,
		}
	)

	local currentCurrent = current
	if FFlagAppChatMessageListV2StableRowCallbacks then
		currentCurrent = useStableRowCallbacks(ref, current.openMomentsDeepLink ~= nil)
	end

	local contextValue = React.useMemo(
		function()
			return {
				conversationId = conversationId,
				width = width,
				wideMode = current.wideMode == true,
				isDebugEnabled = current.isDebugEnabled == true,
				lastIncomingChatMessageId = refCurrent,
				viewProfileOnAvatarPressed = current.viewProfileOnAvatarPressed ~= false,
				inputBoxRef = current.inputBoxRef,
				closeKeyboard = currentCurrent.closeKeyboard or noop,
				onDetailsOpened = currentCurrent.onDetailsOpened or noop,
				openGameDetailsPage = currentCurrent.openGameDetailsPage or noop,
				openMomentsDeepLink = currentCurrent.openMomentsDeepLink,
				openViewProfile = currentCurrent.openViewProfile or noop,
				invalidMessageTypeText = current.invalidMessageTypeText,
				messageDefaultNoticeText = current.messageDefaultNoticeText,
				messageModeratedNoticeText = current.messageModeratedNoticeText,
				messageHiddenNoticeText = current.messageHiddenNoticeText,
				unknownUserText = current.unknownUserText,
			}
		end,
		{
			conversationId,
			width,
			refCurrent,
			current.wideMode,
			current.isDebugEnabled,
			current.viewProfileOnAvatarPressed,
			current.inputBoxRef,
			currentCurrent.closeKeyboard,
			currentCurrent.onDetailsOpened,
			currentCurrent.openGameDetailsPage,
			currentCurrent.openMomentsDeepLink,
			currentCurrent.openViewProfile,
			current.invalidMessageTypeText,
			current.messageDefaultNoticeText,
			current.messageModeratedNoticeText,
			current.messageHiddenNoticeText,
			current.unknownUserText,
		}
	)

	return {
		contextValue = contextValue,
		listProps = clone,
		isLoading = isInitialMessageLoading,
		isListVisible = v3,
		showLoadingSkeleton = FFlagAppChatConversationLoadingSkeleton,
	}
end

return useMessageListV2ViewModel