local IXPService = game:GetService("IXPService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatPerfExperimentation = require(parent.SocialExperiments).AppChatPerfExperimentation
local AppPage = require(parent.RobloxAppEnums).AppPage
local coreGui = require(parent.ReactFocusNavigation).EngineInterface.CoreGui
local FocusNavigationService = require(parent.ReactFocusNavigation).FocusNavigationService
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local SharedFlags = require(parent.SharedFlags)
local Signal = require(parent.AppCommonLib).Signal
local Signals = require(parent.Signals)
local SocialCarousel = require(parent.SocialCarousel)
local SocialExperiments = require(parent.SocialExperiments)
local Foundation = require(parent.Foundation)
local ViewRecycler = require(parent.ViewRecycler)
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local FFlagAppChatConversationListViewRecyclerConsoleProps = require(AppChat.Flags.FFlagAppChatConversationListViewRecyclerConsoleProps)
local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)

local FFlagFriendsChatUseViewRecyclerConversationList = require(AppChat.Flags.FFlagFriendsChatUseViewRecyclerConversationList)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)
local createScrollIntervalTracker = require(AppChat.Telemetry.createScrollIntervalTracker)

local Constants = SocialCarousel.Constants
local Enums = SocialCarousel.Enums

local SquadQuickStartExperimentation = SocialExperiments.SquadQuickStartExperimentation

local ConversationListItemKind = require(script.Parent.ConversationListItemKind)
local ConversationListViewRecyclerItems = require(script.Parent.ConversationListViewRecyclerItems)
local ConversationListTrailingItems = require(script.Parent.ConversationListTrailingItems)
local ConversationRowLookup = require(script.Parent.ConversationRowLookup)
local defineFastInt = game:DefineFastInt("AppChatChatLandingInitialFetchLimit", 5)
local FFlagAppIaScrollAway = SharedFlags.FFlagAppIaScrollAway
local FFlagFriendsChatSuggestedUsers = SharedFlags.FFlagFriendsChatSuggestedUsers

local defineFastInt2 = game:DefineFastInt("AppChatChatLandingInitialFetchMinimumConversations", 30)

local FFlagAppChatRemoveConversationListDividerIxpEnabled = require(AppChat.Flags.FFlagAppChatRemoveConversationListDividerIxpEnabled)

local FStringAppChatRemoveConversationListDividerIxpLayer = require(AppChat.Flags.FStringAppChatRemoveConversationListDividerIxpLayer)
local FFlagAppChatReactionsIxpEnabled = require(AppChat.Flags.FFlagAppChatReactionsIxpEnabled)
local logReactionsIxpExposure = require(AppChat.Utils.logReactionsIxpExposure)

local defineFastInt3 = game:DefineFastInt("AppChatPerfChatLandingPaginationOnStartReachedUnits", 1)

local defineFastInt4 = game:DefineFastInt("AppChatPerfChatLandingPaginationOnEndReachedUnits", 10)

local PartyPageCarouselExperimentation = require(parent.SocialExperiments).PartyPageCarouselExperimentation

local result = require(script.Parent.Logger):new(script.Name)

local duration = game:DefineFastInt("AppChatConversationListScrollBarIdleHideMs", 1500) / 1000
local options = {
	dampingRatio = 1,
	frequency = 2,
	restingVelocityLimit = 0.1,
	restingPositionLimit = 0.1,
}

local function noop() end

local v = {
	entryHeight = 64,
	itemList = {},
	Size = UDim2.fromScale(1, 1),
	LayoutOrder = 1,
	onScrollUpdate = noop,
	navigateToConversationFromUserId = noop,
	navigateToQuickStartSquadInviteFriends = noop,
	navigateToSquadLobby = noop,
	fireConversationImpressionEvent = noop,
	fireConversationClickedEvent = noop,
	showHeaderEntries = true,
	rowProps = {},
}

local function getAutoLoadNextRequestKey(itemList): string -- 1 equivalent call inferred from this helper
	local id = if itemList[1] ~= nil then itemList[1].id else nil
	local id2 = if itemList[#itemList] ~= nil then itemList[#itemList].id else nil
	return `{#itemList}:{tostring(id)}:{tostring(id2)}`
end

local function buildConversationItems(itemList, presentationSignal)
	local conversations = table.create(#itemList)
	for k, item in itemList do
		conversations[k] = ConversationListViewRecyclerItems.conversation(item.id, presentationSignal)
	end
	return conversations
end

local function buildTrailingItems(trailingItems, presentationSignal)
	local trailingItems2 = table.create(#trailingItems)
	for k, trailingItem in trailingItems do
		trailingItems2[k] = if trailingItem.kind == ConversationListItemKind.SuggestedUser or trailingItem.kind == ConversationListItemKind.SuggestedUserPlaceholder
			then ConversationListViewRecyclerItems.suggestedUser(trailingItem, presentationSignal)
			else trailingItem
	end

	return trailingItems2
end

local function hideLastConversationDivider(conversationItems) -- 1 equivalent call inferred from this helper
	local len = #conversationItems
	if len == 0 then
		return conversationItems
	end
	local clone = table.clone(conversationItems)
	local entry = clone[len]
	clone[len] = ConversationListViewRecyclerItems.conversation(entry.id, entry.presentationSignal, true)
	return clone
end

local function concatItems(list, list2)
	local list3 = table.create(#list + #list2)
	table.move(list, 1, #list, 1, list3)
	table.move(list2, 1, #list2, #list + 1, list3)
	return list3
end

local function usePresentationSignal(p)
	local result = React.useState(function()
		local signal, set = Signals.createSignal(p)
		return {
			get = signal,
			set = set,
		}
	end)

	React.useLayoutEffect(function()
		result.set(p)
	end, { result, p })

	return result.get
end

local function useListHandle(handleRef, ancestor) -- 1 equivalent call inferred from this helper
	React.useEffect(function()
		if handleRef == nil then
			return nil
		end
		handleRef.current = {
			findRow = function(p: string)
				if ancestor == nil then
					return nil
				end
				return ConversationRowLookup.findVisibleRow(ancestor, p)
			end,
			getConversationId = function(instance)
				if ancestor == nil or not instance:IsDescendantOf(ancestor) then
					return nil
				end
				return ConversationRowLookup.getConversationId(instance)
			end,
			onRowReused = ConversationRowLookup.onConversationChanged,
		}
		return function()
			handleRef.current = nil
		end
	end, { handleRef, ancestor })
end

local function usePagination(data, itemList)
	local ref = React.useRef(0)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(false)
	local autoLoadNextRequestKey = React.useMemo(function()
		return getAutoLoadNextRequestKey(itemList) -- inferred equivalent call
	end, { itemList })
	local flag = data.loadNext ~= nil and not data.isLoadingNext and not data.oldestConversationIsFetched

	React.useEffect(function()
		if ref3.current and not data.isLoadingNext then
			ref2.current = nil
		end
		ref3.current = data.isLoadingNext == true
	end, { data.isLoadingNext })

	local callback = React.useCallback(function(): boolean
		if not flag or ref2.current == autoLoadNextRequestKey then
			return false
		end

		ref2.current = autoLoadNextRequestKey
		data.loadNext()
		return true
	end, { flag, autoLoadNextRequestKey, data.loadNext })

	React.useEffect(function()
		if flag and ref.current < defineFastInt and #itemList < defineFastInt2 then
			local current = ref.current + 1
			if callback() then
				ref.current = current
				result:info(
					"Loading more conversations because the list (count: {} out of {}) is not enough (attempt {} out of {})",
					#itemList,
					defineFastInt2,
					ref.current,
					defineFastInt
				)
			end
		end
	end, { itemList, flag, callback })

	local callback2 = React.useCallback(function()
		if callback() then
			result:debug("ViewRecycler onEndReached - Loading more conversations")
		end
	end, { callback })

	local callback3 = React.useCallback(function()
		if data.loadPrevious ~= nil and not data.isLoadingPrevious then
			result:debug("ViewRecycler onStartReached - Loading previous conversations")
			data.loadPrevious()
		end
	end, { data.loadPrevious, data.isLoadingPrevious })

	return flag, callback, callback3, callback2
end

local function useUnderfillPagination(callback)
	local ref = React.useRef(0)
	local ref2 = React.useRef(0)
	local callback2 = React.useCallback(function()
		if ref2.current > 0 and ref.current > 0 and ref2.current <= ref.current and callback() then
			result:info("Loading more conversations because ViewRecycler content does not fill the viewport")
		end
	end, { callback })

	local callback3 = React.useCallback(function(p)
		ref.current = p.Y
		callback2()
	end, { callback2 })
	local callback4 = React.useCallback(function(current)
		ref2.current = current
		callback2()
	end, { callback2 })

	return callback3, callback4
end

local function useScrollTracking(onScrollUpdate, callback)
	local signal = React.useMemo(function()
		return Signal.new()
	end, {})
	local ref = React.useRef(nil)
	local state, setState = React.useState(nil)

	local callback2 = React.useCallback(function(y)
		if FFlagAppChatPerfTracking and ref.current then
			ref.current.onScrollTick()
		end
		if callback ~= nil then
			callback()
		end

		signal:fire()
		onScrollUpdate({ CanvasPosition = Vector2.new(0, y) })
	end, { signal, onScrollUpdate, callback })

	local callback3 = React.useCallback(function(p)
		setState(p)
	end, {})

	React.useEffect(function()
		if state == nil then
			return nil
		end

		state.Selectable = false
		if FFlagAppChatPerfTracking then
			ref.current = createScrollIntervalTracker(AppChatPerfTracker.Events.ScrollConversationList, state)
		end

		return function()
			if ref.current then
				ref.current.cleanup()
				ref.current = nil
			end
		end
	end, { state })

	return signal, callback3, callback2, state
end

local functions = table.freeze({
	recordMeasurementAndShouldUpdateEstimates = function(_: number): boolean
		return false
	end,
})

local function useMeasuredLayout(estimatedItemLength, hasRenderSuggestedUser: boolean)
	local estimatedItemLength2 = if hasRenderSuggestedUser then estimatedItemLength else 0
	local measured = React.useMemo(function()
		return ViewRecycler.Layout.measured({
			estimatedItemLength = estimatedItemLength,
			estimationPolicy = if hasRenderSuggestedUser then functions else nil,
		})
	end, { hasRenderSuggestedUser, estimatedItemLength2 })

	React.useEffect(function()
		return function()
			measured.destroy()
		end
	end, { measured })

	return measured
end

local function useConversationListScrollbar(showScrollbarOnScroll, scrollbarThickness, color3)
	local ref = React.useRef(nil)
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(1)

	local callback = React.useCallback(function()
		if not showScrollbarOnScroll then
			return
		end
		if ref.current ~= nil then
			pcall(task.cancel, ref.current)
			ref.current = nil
		end

		fn(ReactOtter.instant(0))
		ref.current = task.delay(duration, function()
			ref.current = nil
			fn(ReactOtter.spring(1, options))
		end)
	end, { showScrollbarOnScroll, fn })

	React.useEffect(function()
		return function()
			if ref.current ~= nil then
				pcall(task.cancel, ref.current)
				ref.current = nil
			end
		end
	end, {})

	return {
		ScrollBarThickness = if showScrollbarOnScroll then scrollbarThickness or 8 else 0,
		ScrollBarImageColor3 = if showScrollbarOnScroll then color3 else nil,
		ScrollBarImageTransparency = if showScrollbarOnScroll then animatedBinding else nil,
	}, callback
end

local function useListData(list, list2)
	local items = React.useMemo(function()
		return concatItems(list, list2)
	end, { list, list2 })

	local result = React.useMemo(function()
		return {
			items = items,
			getItemKey = ConversationListViewRecyclerItems.getItemKey,
		}
	end, { items })

	return result, items
end

local function useCanvasBottomPadding(list, canvasBottomPadding, none) -- 1 equivalent call inferred from this helper
	return React.useMemo(function()
		if canvasBottomPadding == nil or canvasBottomPadding <= 0 then
			return list
		end
		return concatItems(list, { ConversationListViewRecyclerItems.canvasBottomPadding(canvasBottomPadding, none) })
	end, { list, canvasBottomPadding, none })
end

local function useLegacyListRef(listRef, p, callback)
	local nativeRef = React.useMemo(function()
		return if p then { current = nil } else nil
	end, { p })
	React.useLayoutEffect(function()
		if listRef == nil then
			return nil
		end
		local nativeScrollRef = if nativeRef ~= nil then { _nativeRef = nativeRef } else nil
		listRef.current = {
			_listRef = {
				_scrollRef = {
					getNativeScrollRef = function()
						return nativeScrollRef
					end,
				},
			},
		}
		return function()
			listRef.current = nil
		end
	end, { listRef, nativeRef })

	return React.useCallback(function(current)
		if nativeRef ~= nil then
			nativeRef.current = current
		end
		callback(current)
	end, { nativeRef, callback })
end

local function ConversationListViewRecycler(p)
	local joined = Cryo.Dictionary.join(v, p)
	local entryHeight = joined.entryHeight
	local itemList = joined.itemList
	local size = joined.Size
	local layoutOrder = joined.LayoutOrder
	local onScrollUpdate = joined.onScrollUpdate
	local navigateToConversationFromUserId = joined.navigateToConversationFromUserId
	local navigateToQuickStartSquadInviteFriends = joined.navigateToQuickStartSquadInviteFriends
	local navigateToSquadLobby = joined.navigateToSquadLobby
	local fireConversationImpressionEvent = joined.fireConversationImpressionEvent
	local fireConversationClickedEvent = joined.fireConversationClickedEvent
	local showHeaderEntries = joined.showHeaderEntries
	local rowProps = joined.rowProps
	local tokens = useTokens()
	local pagination, callback, callback2, callback3 = usePagination(joined, itemList)
	local onViewportChanged, onContentLengthChanged = useUnderfillPagination(callback)
	local conversationListScrollbar, callback4 = useConversationListScrollbar(
		joined.showScrollbarOnScroll == true,
		joined.scrollbarThickness,
		tokens.Color.Content.Emphasis.Color3
	)

	local scrollViewPositionChangedSignal, callback5, onScrollOffsetChanged, state = useScrollTracking(onScrollUpdate, callback4)
	useListHandle(joined.handleRef, state) -- inferred equivalent call

	React.useEffect(function()
		if not FFlagFriendsChatUseViewRecyclerConversationList or joined.shouldLogPerfExposure ~= false then
			AppChatPerfExperimentation.logExposure()
		end
		if joined.shouldLogHeaderEntryExposures ~= false then
			PartyPageCarouselExperimentation.logExposure()
			if SquadQuickStartExperimentation.isLogExposureEnabled then
				SquadQuickStartExperimentation.logExposure()
			end

			if FFlagAppChatRemoveConversationListDividerIxpEnabled then
				IXPService:LogFlagLinkedUserLayerExposure(FStringAppChatRemoveConversationListDividerIxpLayer)
			end

			if FFlagAppChatReactionsIxpEnabled then
				logReactionsIxpExposure()
			end
		end
	end, {})

	React.useEffect(function()
		local focusNavigationService = FocusNavigationService.new(coreGui)
		return function()
			focusNavigationService:teardown()
		end
	end, {})

	local canAccessParty = joined.canAccessParty == true
	local isPartyQuickStartEnabled = joined.isPartyQuickStartEnabled
	local result = React.useMemo(function()
		return {
			appPage = AppPage.Chat,
			impressionTag = if joined.isInExperience
				then Constants.ANALYTICS.SRC.PARTY_PAGE_IN_EXP
				else Constants.ANALYTICS.SRC.PARTY_PAGE_UA,
			scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
			sortId = 0,
			sortIndex = 1,
		}
	end, { joined.isInExperience, scrollViewPositionChangedSignal })

	local onActivated = React.useCallback(function(p)
		navigateToConversationFromUserId(p.id)
	end, { navigateToConversationFromUserId })

	local result2 = React.useMemo(function()
		return {
			{
				tileGroup = Enums.TileGroup.StartSquad,
				onActivated = navigateToQuickStartSquadInviteFriends,
			},
			{
				tileGroup = Enums.TileGroup.FriendsList,
				onActivated = onActivated,
			},
		}
	end, { navigateToQuickStartSquadInviteFriends, onActivated })

	local result3 = React.useMemo(function()
		return {
			entryHeight = entryHeight,
			isSquadEnabled = canAccessParty,
			isWideMode = joined.isWideMode,
			onActivated = joined.onActivated,
			onSquadJoinButtonActivated = navigateToSquadLobby,
			fireImpressionEvent = fireConversationImpressionEvent,
			fireClickEvent = fireConversationClickedEvent,
			showBackground = rowProps.showBackground,
			localUserId = joined.localUserId,
			isDebugEnabled = joined.isDebugEnabled == true,
			markRows = joined.handleRef ~= nil,
		}
	end, {
		entryHeight,
		canAccessParty,
		joined.isWideMode,
		joined.onActivated,
		navigateToSquadLobby,
		fireConversationImpressionEvent,
		fireConversationClickedEvent,
		rowProps.showBackground,
		joined.localUserId,
		joined.isDebugEnabled,
		joined.handleRef,
	})
	local presentationSignal = usePresentationSignal(result3)

	local flag = joined.filterText == "" or joined.filterText == nil
	local v2 = showHeaderEntries and flag
	local partyPageCarouselEnabled = PartyPageCarouselExperimentation.getPartyPageCarouselEnabled()
	local list = React.useMemo(function()
		local list = {}
		if FFlagAppIaScrollAway and joined.canvasTopPadding ~= nil and joined.canvasTopPadding > 0 then
			table.insert(
				list,
				ConversationListViewRecyclerItems.canvasTopPadding(joined.canvasTopPadding, tokens.Color.None)
			)
		end
		if v2 then
			table.insert(list, ConversationListViewRecyclerItems.chatLandingModal())
			if
				isPartyQuickStartEnabled
				and partyPageCarouselEnabled
				and (joined.isWideMode or not joined.isInExperience)
			then
				table.insert(
					list,
					ConversationListViewRecyclerItems.socialCarousel(result2, joined.isInExperience, result)
				)
			elseif isPartyQuickStartEnabled and not partyPageCarouselEnabled then
				table.insert(list, ConversationListViewRecyclerItems.quickStart(entryHeight))
			end
			if joined.showGroupsLink == true then
				table.insert(list, ConversationListViewRecyclerItems.groupLink(entryHeight))
			end
		end
		return list
	end, {
		v2,
		isPartyQuickStartEnabled,
		partyPageCarouselEnabled,
		joined.isWideMode,
		joined.isInExperience,
		joined.showGroupsLink,
		joined.canvasTopPadding,
		tokens.Color.None,
		result2,
		result,
		entryHeight,
	})
	local conversationItems = React.useMemo(function()
		return buildConversationItems(itemList, presentationSignal)
	end, { itemList, presentationSignal })
	local result4 = React.useMemo(function()
		return { renderSuggestedUser = joined.renderSuggestedUser }
	end, { joined.renderSuggestedUser })
	local presentationSignal2 = usePresentationSignal(result4)
	local trailingItems = joined.trailingItems
	local trailingItems2 = React.useMemo(function()
		if trailingItems == nil or #trailingItems == 0 then
			return nil
		end
		return buildTrailingItems(trailingItems, presentationSignal2)
	end, { trailingItems, presentationSignal2 })
	local list2 = React.useMemo(function()
		if trailingItems2 == nil then
			return conversationItems
		end
		if FFlagFriendsChatSuggestedUsers then
			return concatItems(hideLastConversationDivider(conversationItems), trailingItems2) -- inferred equivalent call
		end
		return concatItems(conversationItems, trailingItems2)
	end, { conversationItems, trailingItems2 })
	local v3 = list2
	if FFlagAppChatConversationListViewRecyclerConsoleProps then
		v3 = useCanvasBottomPadding(list2, joined.canvasBottomPadding, tokens.Color.None) -- inferred equivalent call
	end
	local listData, items = useListData(list, v3)
	local scrollingFrameRef = callback5
	if FFlagAppChatConversationListViewRecyclerConsoleProps then
		scrollingFrameRef = useLegacyListRef(joined.listRef, #items > 0, callback5)
	end
	local layout = useMeasuredLayout(entryHeight, joined.renderSuggestedUser ~= nil)

	if #items == 0 then
		return React.createElement(View, {
			Size = size,
			backgroundStyle = tokens.Color.None,
			BorderSizePixel = 0,
			LayoutOrder = layoutOrder,
		})
	end

	return React.createElement(View, {
		Size = size,
		backgroundStyle = tokens.Color.None,
		BorderSizePixel = 0,
		LayoutOrder = layoutOrder,
	}, {
		List = React.createElement(ViewRecycler.VirtualList, {
			data = listData,
			layout = layout,
			overscan = 2,
			axis = ViewRecycler.Axis.Y,
			itemType = ConversationListViewRecyclerItems.getItemType,
			scrollingFrameRef = scrollingFrameRef,
			onViewportChanged = onViewportChanged,
			onContentLengthChanged = onContentLengthChanged,
			onScrollOffsetChanged = onScrollOffsetChanged,
			onStartReached = if joined.loadPrevious ~= nil and not joined.isLoadingPrevious then callback2 else nil,
			onEndReached = if pagination then callback3 else nil,
			startReachedThreshold = entryHeight * defineFastInt3,
			endReachedThreshold = entryHeight * defineFastInt4,
			autoScrollOnChange =
				if joined.holdScrollPositionOnChange then nil else ViewRecycler.AutoScrollPolicy.WhenAtStart,
			autoScrollThreshold = 33,
			scrollingFrameProps = {
				Name = "RCTScrollView",
				BackgroundTransparency = 1,
				ScrollBarThickness = conversationListScrollbar.ScrollBarThickness,
				ScrollBarImageColor3 = conversationListScrollbar.ScrollBarImageColor3,
				ScrollBarImageTransparency = conversationListScrollbar.ScrollBarImageTransparency,
				BorderSizePixel = 0,
				ScrollingEnabled =
					if FFlagAppChatConversationListViewRecyclerConsoleProps then joined.scrollEnabled ~= false else nil,
			},
		}),
	})
end

return React.memo(ConversationListViewRecycler)