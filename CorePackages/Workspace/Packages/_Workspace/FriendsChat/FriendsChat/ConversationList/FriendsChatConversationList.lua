local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local ReactIs = require(parent.ReactIs)
local ReactOtter = require(parent.ReactOtter)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local Promise = require(parent.Promise)
local useLocalization = Localization.Hooks.useLocalization

local AppChat = require(parent.AppChat)
local useConversationSearch = require(parent.AppChat.useConversationSearch)
local ChatPlacementContext = require(parent.AppChat.ChatPlacementContext)
local ConversationListTrailingItems = require(parent.AppChat.ConversationListTrailingItems)
local searchIntroducedConversationIds = require(parent.AppChat.searchIntroducedConversationIds)

local FFlagFriendsChatServerSideConversationSearch = require(FriendsChat.Flags.FFlagFriendsChatServerSideConversationSearch)

local FFlagFriendsChatUseViewRecyclerConversationList = require(FriendsChat.Flags.FFlagFriendsChatUseViewRecyclerConversationList)
local FFlagFriendsChatConversationListFocusNav = require(parent.SharedFlags).FFlagFriendsChatConversationListFocusNav
local FFlagExpChatTabShortcutNav = require(parent.SharedFlags).FFlagExpChatTabShortcutNav
local VirtualizedList = require(parent.VirtualizedList)
local BidirectionalFlatList = VirtualizedList.BidirectionalFlatList
local useChatPlatform = require(parent.ExpChatIntegration.useChatPlatform)
local useChatInputBarSettings = require(parent.ExpChatIntegration.useChatInputBarSettings)
local useInterpolatedClientSettings = require(parent.ExpChatIntegration.useInterpolatedClientSettings)
local useChatWindowSettings = require(parent.ExpChatIntegration.useChatWindowSettings)

local ExpChatConversationListAdapter = require(script.Parent.ExpChatConversationListAdapter)
local useFocusConversationList = require(script.Parent.useFocusConversationList)
local getConversationRowHeight = require(script.Parent.getConversationRowHeight)
local resolveListState = require(script.Parent.resolveListState)
local useConversationListPagination = require(script.Parent.useConversationListPagination)
local useChatWindowReport = require(script.Parent.Parent.Utils.useChatWindowReport)
local LayoutConstants = require(FriendsChat.LayoutConstants)
local useChatSearchSession = require(parent.AppChat.useChatSearchSession)
local useChatSearchResultsTelemetry = require(parent.AppChat.useChatSearchResultsTelemetry)
local FFlagAppChatSearchSessionTelemetry = require(parent.AppChat.FFlagAppChatSearchSessionTelemetry)
local FFlagAppChatSearchSendPlacement = require(parent.AppChat.FFlagAppChatSearchSendPlacement)

local useFriendsChatLandingTelemetry = require(script.Parent.Parent.Telemetry.ChatLanding.useFriendsChatLandingTelemetry)
local getLandingEmptyStateType = require(script.Parent.Parent.Telemetry.ChatLanding.getLandingEmptyStateType)

local useSuggestedUsersImpressionTelemetry = require(script.Parent.Parent.Telemetry.ChatLanding.useSuggestedUsersImpressionTelemetry)
local useSuggestedUserItems = require(script.Parent.SuggestedUsers.useSuggestedUserItems)
local renderSuggestedUser = require(script.Parent.SuggestedUsers.renderSuggestedUser)
local shouldHideSearchBar = require(script.Parent.shouldHideSearchBar)
local useIsUnderFriendCountThreshold = require(script.Parent.SuggestedUsers.useIsUnderFriendCountThreshold)
local FFlagFriendsChatSuggestedUsers = require(FriendsChat.Flags.FFlagFriendsChatSuggestedUsers)

local FFlagFriendsChatSuggestedUsersImpressionTelemetry = require(FriendsChat.Flags.FFlagFriendsChatSuggestedUsersImpressionTelemetry)

local ButtonVariant = Foundation.Enums.ButtonVariant
local Icon = Foundation.Icon
local IconButton = Foundation.IconButton
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local Text = Foundation.Text
local View = Foundation.View
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useTextSizeOffset = Foundation.Hooks.useTextSizeOffset
local useTokens = Foundation.Hooks.useTokens

local ConversationListViewRecycler = AppChat.Components.ChatLanding.ConversationListViewRecycler
local ConversationRow = AppChat.Components.ChatLanding.ConversationRow
local getConversationTitle = ExpChatConversationListAdapter.getConversationTitle
local useConversationList = AppChat.Hooks.useConversationList

local autoscrollToTopThreshold = game:DefineFastInt("FriendsChatConversationListAutoscrollToTopThreshold", 33)

local initialNumToRender = game:DefineFastInt("FriendsChatConversationListInitialNumToRender", 8)

local defineFastInt = game:DefineFastInt("FriendsChatConversationListPaginationThresholdRows", 10)

local defineFastInt2 = game:DefineFastInt("FriendsChatConversationListScrollbarIdleHideMs", 1500)

local defineFastInt3 = game:DefineFastInt("FriendsChatConversationListScrollbarThickness", 8)
local windowSize = game:DefineFastInt("FriendsChatConversationListWindowSize", 2)
local FFlagFriendsChatScaleConversationRowHeight = require(FriendsChat.Flags.FFlagFriendsChatScaleConversationRowHeight)
local FFlagFriendsChatLandingTelemetryFields = require(FriendsChat.Flags.FFlagFriendsChatLandingTelemetryFields)

local flag = not FFlagFriendsChatUseViewRecyclerConversationList
local duration = defineFastInt2 / 1000
local options = {
	dampingRatio = 1,
	frequency = 2,
	restingVelocityLimit = 0.1,
	restingPositionLimit = 0.1,
}

local options2 = {
	NoFriends = "Feature.Chat.Text.NoFriends",
	SearchPlaceholder = "CommonUI.Controls.Action.Search",
	Loading = "Feature.Chat.Label.Loading",
	NoChatFound = "Feature.Chat.Label.NoChatFound",
	SomethingWentWrong = "CommonUI.Messages.Response.SomethingWentWrong",
}

local function getColorStyle(color, transparency) -- 3 equivalent calls inferred from this helper
	return {
		Color3 = color,
		Transparency = transparency,
	}
end

local function getTransparencyOrBindingValue(backgroundTransparency: number, transparencyValue) -- 2 equivalent calls inferred from this helper
	if ReactIs.isBinding(transparencyValue) then
		return transparencyValue:map(function(value: number)
			return backgroundTransparency + value * (1 - backgroundTransparency)
		end)
	end

	return transparencyValue
end

local function getTextTransparency(textTransparency, transparency: number) -- 1 equivalent call inferred from this helper
	if ReactIs.isBinding(textTransparency) then
		return textTransparency:map(function(value: number)
			return transparency + value * (1 - transparency)
		end)
	end

	return transparency
end

local function mergeTransparency(transparency: number, items)
	local list = {}
	local currentTransparency = transparency
	for _, item in items do
		if ReactIs.isBinding(item) then
			table.insert(list, item)
		else
			currentTransparency += (item or 0) * (1 - currentTransparency)
		end
	end

	if #list == 0 then
		return currentTransparency
	end

	return React.joinBindings(list):map(function(items)
		local currentTransparency2 = currentTransparency
		for _, item in items do
			currentTransparency2 += item * (1 - currentTransparency2)
		end
		return currentTransparency2
	end)
end

local function normalizeSearchText(text: string?): string -- 1 equivalent call inferred from this helper
	return string.lower(text or "")
end

local function containsSearchText(value: string?, pattern: string): boolean -- 2 equivalent calls inferred from this helper
	if pattern == "" then
		return true
	end
	return string.find(string.lower(value or ""), pattern, 1, true) ~= nil
end

local function FriendsChatConversationList(props)
	local tokens = useTokens()
	local textSizeOffset
	if FFlagFriendsChatScaleConversationRowHeight then
		textSizeOffset = useTextSizeOffset()
	end
	local getTransparencyStore = useChatPlatform().getTransparencyStore
	local chatWindowSettings = useChatWindowSettings()
	local result = React.useMemo(function()
		return {
			BackgroundColor3 = chatWindowSettings.ChatWindowBackgroundColor3,
			BackgroundTransparency = chatWindowSettings.ChatWindowBackgroundTransparency,
		}
	end, { chatWindowSettings })
	local propsChatWindowSettings = props.chatWindowSettings or result
	local localization = useLocalization(options2)
	local interpolatedClientSettings = useInterpolatedClientSettings(propsChatWindowSettings)
	local backgroundTransparency = interpolatedClientSettings.BackgroundTransparency
	local backgroundColor3 = interpolatedClientSettings.BackgroundColor3 or propsChatWindowSettings.BackgroundColor3
	local transparencyValue = props.transparencyValue or chatWindowSettings.ChatWindowBackgroundTransparency
	local transparencyOrBindingValue
	if props.transparencyValue == nil then
		transparencyOrBindingValue = 0
	else
		transparencyOrBindingValue = getTransparencyOrBindingValue(0, transparencyValue) -- inferred equivalent call
	end

	local textTransparency = props.textTransparency or React.createBinding(0)

	local mergedTransparency = mergeTransparency(tokens.Color.Content.Default.Transparency, {
		textTransparency,
		transparencyOrBindingValue,
	})

	local textTransparency2 = mergeTransparency(tokens.Color.Content.Emphasis.Transparency, {
		textTransparency,
		transparencyOrBindingValue,
	})

	local transparency = mergeTransparency(tokens.Color.Stroke.Default.Transparency, { transparencyOrBindingValue })
	local size_1200 = tokens.Size.Size_1200

	local conversationRowHeight = getConversationRowHeight(
		tokens.Size.Size_1400,
		textSizeOffset or 0,
		FFlagFriendsChatScaleConversationRowHeight
	)

	local chatInputBarSettings = useChatInputBarSettings()
	local size
	if props.isSpatialUIEnabled and chatInputBarSettings and chatInputBarSettings.SpatialPanelTextSize then
		size = chatInputBarSettings.SpatialPanelTextSize
	elseif chatInputBarSettings then
		size = chatInputBarSettings.TextSize
	else
		size = tokens.Typography.CaptionMedium.FontSize
	end
	local v = size or tokens.Typography.CaptionMedium.FontSize
	local sum = LayoutConstants.InputBarTopPadding + LayoutConstants.InputBarBottomPadding
		+ LayoutConstants.InputBarTextVerticalPadding + v

	local text, setText = React.useState("")

	local selectionImageObject
	if FFlagExpChatTabShortcutNav then
		selectionImageObject = Foundation.Hooks.useCursor(Foundation.Enums.CursorType.RoundedRect)
	end
	local ref = React.useRef(nil)

	local visible = props.visible ~= false
	local conversationList = useConversationList(visible)
	local conversationListPagination = useConversationListPagination(visible, conversationList.listStatus)
	local listStatus = conversationList.listStatus
	local items = conversationList.items
	local result2 = React.useMemo(function()
		if FFlagFriendsChatServerSideConversationSearch then
			return items
		end
		local searchText = normalizeSearchText(text) -- inferred equivalent call
		local result = {}

		for _, item in items do
			local conversationTitle = getConversationTitle(item) or item.title or item.titleForViewer
			local previewContent = item.previewContent
			if containsSearchText(conversationTitle, searchText) or containsSearchText(previewContent, searchText) then -- inferred equivalent call
				table.insert(result, item)
			end
		end

		return result
	end, { items, text })

	local v2
	if FFlagFriendsChatServerSideConversationSearch then
		local conversationSearch = useConversationSearch(
			text,
			visible,
			if FFlagAppChatSearchSendPlacement then ChatPlacementContext.Enum.InExperienceFriendsTab else nil
		)
		v2 = conversationSearch
		if FFlagAppChatSearchSessionTelemetry then
			useChatSearchResultsTelemetry(conversationSearch)
		end
	end

	local v3 = if v2 ~= nil and v2.isActive then v2 else nil

	local listState = resolveListState({
		items = if FFlagFriendsChatServerSideConversationSearch then items else result2,
		totalCount = #items,
		isFetching = listStatus.isFetchingConversations == true,
		hasError = listStatus.error ~= nil,
		hasFetchedInitialPage = listStatus.hasFetchedInitialPage == true,
		isFetchingNextPage = listStatus.isFetchingNextPage == true,
		oldestConversationIsFetched = listStatus.oldestConversationIsFetched == true or listStatus.isExhausted == true,
		loadNext = conversationListPagination.loadNext,
	}, v3)
	local items2 = listState.items
	local shouldOfferRetry = listState.shouldOfferRetry
	local hasSearchText = text ~= ""

	local v4 = if FFlagFriendsChatServerSideConversationSearch then v3 ~= nil else hasSearchText

	local landingEmptyStateType
	if FFlagFriendsChatLandingTelemetryFields then
		landingEmptyStateType = getLandingEmptyStateType(listState, hasSearchText)
	end

	if FFlagAppChatSearchSessionTelemetry then
		useChatSearchSession(v4 and props.visible ~= false, FFlagFriendsChatServerSideConversationSearch)
	end

	local friendsChatLandingTelemetry = useFriendsChatLandingTelemetry({
		conversations = items,
		displayedConversations = items2,
		isFiltered = v4,
		emptyStateType = landingEmptyStateType,
	})
	local v5 = {
		searchPlaceholder = localization.SearchPlaceholder,
		loadingConversations = localization.Loading,
		loadConversationsError = localization.SomethingWentWrong,
		noLoadedConversationsFound = localization.NoChatFound,
		noFriends = localization.NoFriends,
	}
	local text2 = if listState.isInitialLoading
		then v5.loadingConversations
		elseif listState.shouldShowBlockingError then v5.loadConversationsError
		elseif listState.shouldShowEmptyState
		then (if listState.hasNoFriends then (if FFlagFriendsChatSuggestedUsers then nil else v5.noFriends) else v5.noLoadedConversationsFound)
		else nil

	local trailingItems
	local hasNewFriend
	local suggestedUsersImpressionTelemetry
	if FFlagFriendsChatSuggestedUsers then
		local suggestedUserItems = useSuggestedUserItems({
			isSearchActive = v4,
			hasFetchedAllConversations = listState.oldestConversationIsFetched == true,
		})
		local items3 = suggestedUserItems.items
		hasNewFriend = suggestedUserItems.hasNewFriend
		trailingItems = React.useMemo(function()
			if #items3 == 0 or shouldOfferRetry then
				return nil
			end
			if text2 == nil then
				return items3
			end
			local list = { ConversationListTrailingItems.statusText("listStatus", text2) }
			table.move(items3, 1, #items3, 2, list)
			return list
		end, { items3, text2, shouldOfferRetry })
		if FFlagFriendsChatSuggestedUsersImpressionTelemetry then
			suggestedUsersImpressionTelemetry = useSuggestedUsersImpressionTelemetry(trailingItems)
		end
	end
	local flag2 = trailingItems ~= nil and text2 ~= nil

	local result3
	local fn
	if FFlagFriendsChatSuggestedUsers then
		local isSearchBoxFocused, setIsSearchBoxFocused = React.useState(false)
		fn = setIsSearchBoxFocused
		result3 = shouldHideSearchBar({
			isUnderFriendCountThreshold = useIsUnderFriendCountThreshold(),

			hasSearchText = hasSearchText,
			isSearchBoxFocused = isSearchBoxFocused,
		})
	end

	local onActivated = React.useCallback(function(p)
		if props.onConversationActivated == nil or p == nil or p.id == nil then
			return
		end

		if FFlagFriendsChatServerSideConversationSearch then
			searchIntroducedConversationIds.remove(p.id)
		end

		props.onConversationActivated(p.id)
	end, { props.onConversationActivated })

	local renderSuggestedUser2
	if FFlagFriendsChatSuggestedUsers then
		renderSuggestedUser2 = React.useCallback(function(p)
			return renderSuggestedUser(p, props.onConversationActivated, suggestedUsersImpressionTelemetry)
		end, { props.onConversationActivated, suggestedUsersImpressionTelemetry })
	end

	local chatWindowReport = useChatWindowReport(props.onAbsoluteSizeChanged)
	local chatWindowReport2 = useChatWindowReport(props.onAbsolutePositionChanged)

	local callback = React.useCallback(function()
		if fn then
			fn(true)
		end
		friendsChatLandingTelemetry.fireSearchActivatedEvent()
		getTransparencyStore(false).setTextboxFocus()
	end, { getTransparencyStore, friendsChatLandingTelemetry.fireSearchActivatedEvent, fn })

	local callback2 = React.useCallback(function()
		if fn then
			fn(false)
		end
		getTransparencyStore(false).clearTextboxFocus()
	end, { getTransparencyStore, fn })

	React.useEffect(function()
		return function()
			getTransparencyStore(false).clearTextboxFocus()
		end
	end, { getTransparencyStore })

	local animatedBinding
	local callback3
	if flag then
		local ref2 = React.useRef(nil)

		local fn2
		animatedBinding, fn2 = ReactOtter.useAnimatedBinding(1)

		callback3 = React.useCallback(function()
			if ref2.current ~= nil then
				pcall(task.cancel, ref2.current)
				ref2.current = nil
			end

			fn2(ReactOtter.instant(0))

			ref2.current = task.delay(duration, function()
				ref2.current = nil
				fn2((ReactOtter.spring(1, options)))
			end)
		end, { fn2 })

		React.useEffect(function()
			return function()
				if ref2.current ~= nil then
					pcall(task.cancel, ref2.current)
					ref2.current = nil
				end
			end
		end, {})
	end

	local callback4 = React.useCallback(
		function(_)
			if flag then
				callback3()
			end

			getTransparencyStore(false).resetAllTransparency()
		end,
		{
			getTransparencyStore,
			if flag then callback3 else nil,
		}
	)

	local id
	if FFlagFriendsChatConversationListFocusNav and items2[1] ~= nil then
		id = tostring(items2[1].id)
	end

	local ref2, v6, handleRef = useFocusConversationList(getTransparencyStore, id)

	local renderItem = React.useCallback(
		function(p)
			local item = p.item
			local id2 = tostring(item.id)
			return React.createElement(ConversationRow, {
				conversationId = id2,
				entryHeight = conversationRowHeight,
				isWideMode = false,
				onActivated = onActivated,
				fireClickEvent = friendsChatLandingTelemetry.fireConversationClickedEvent,
				fireImpressionEvent = friendsChatLandingTelemetry.fireConversationImpressionEvent,
				showBackground = false,
				localUserId = props.localUserId,

				ref = if FFlagFriendsChatConversationListFocusNav and id2 == id then v6 else nil,
			})
		end,
		{
			conversationRowHeight,
			friendsChatLandingTelemetry.fireConversationClickedEvent,
			friendsChatLandingTelemetry.fireConversationImpressionEvent,
			onActivated,
			props.localUserId,
			id,
			v6,
		}
	)

	local getItemLayout = React.useCallback(function(_, index: number)
		return {
			length = conversationRowHeight,
			offset = conversationRowHeight * (index - 1),
			index = index,
		}
	end, { conversationRowHeight })

	local loadNext = React.useCallback(function()
		listState.loadNext()
	end, { listState.loadNext })

	local onContentSizeChange = React.useCallback(function(_: number, y: number)
		local current = ref.current
		if current ~= nil and y <= current.AbsoluteSize.Y then
			loadNext()
		end
	end, { loadNext })

	local onEndReached = React.useCallback(function()
		loadNext()
		return Promise.resolve()
	end, { loadNext })

	local callback5 = React.useCallback(function(guiObject)
		setText(guiObject.Text)
	end, {})

	local onActivated2 = React.useCallback(function()
		setText("")
	end, {})

	local isLoadingNextPage = listState.isLoadingNextPage
	local oldestConversationIsFetched = listState.oldestConversationIsFetched

	local listKey
	if FFlagFriendsChatServerSideConversationSearch then
		listKey = listState.listKey
	end

	local list = if FFlagFriendsChatUseViewRecyclerConversationList
		then React.createElement(ConversationListViewRecycler, {
			key = listKey,
			Size = UDim2.fromScale(1, 1),
			entryHeight = conversationRowHeight,
			itemList = items2,
			loadNext = loadNext,
			isLoadingNext = isLoadingNextPage,
			oldestConversationIsFetched = oldestConversationIsFetched,
			isWideMode = false,
			showScrollbarOnScroll = true,
			scrollbarThickness = defineFastInt3,
			onScrollUpdate = callback4,
			rowProps = {
				showBackground = false,
				localUserId = props.localUserId,
			},
			localUserId = props.localUserId,
			showHeaderEntries = false,
			shouldLogHeaderEntryExposures = false,
			shouldLogPerfExposure = false,

			handleRef = handleRef,
			onActivated = onActivated,
			fireConversationClickedEvent = friendsChatLandingTelemetry.fireConversationClickedEvent,
			fireConversationImpressionEvent = friendsChatLandingTelemetry.fireConversationImpressionEvent,
			trailingItems = trailingItems,
			renderSuggestedUser = renderSuggestedUser2,
			holdScrollPositionOnChange = hasNewFriend,
		})
		else React.createElement(BidirectionalFlatList, {
			key = listKey,
			data = items2,
			renderItem = renderItem,
			getItemLayout = getItemLayout,
			keyExtractor = function(p): string
				return tostring(p.id)
			end,
			compareItemData = function(a, b): boolean
				return a.id == b.id
			end,
			style = {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarImageTransparency = if flag then animatedBinding else nil,
				ScrollBarThickness = defineFastInt3,
				Selectable = false,
			},
			contentContainerStyle = {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			},
			windowSize = windowSize,
			initialNumToRender = initialNumToRender,
			onScroll = callback4,
			onContentSizeChange = onContentSizeChange,
			onEndReached = onEndReached,
			onEndReachedThreshold = conversationRowHeight * defineFastInt,
			AutomaticCanvasSize = Enum.AutomaticSize.XY,
			CanvasSize = UDim2.fromScale(0, 0),
			autoscrollToTopThreshold = autoscrollToTopThreshold,
			enableAutoscrollToTop = true,
		})

	local element = React.createElement("Frame", {
		Name = "chatWindow",
		Active = true,
		BackgroundColor3 = backgroundColor3,
		BackgroundTransparency = getTransparencyOrBindingValue(backgroundTransparency, transparencyValue), -- inferred equivalent call
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = props.LayoutOrder or 1,

		Size = props.size or UDim2.new(
			1,
			0,
			1,
			LayoutConstants.PanelTopSpacerHeight + sum + LayoutConstants.PanelBottomCornerRadius
		),
		Visible = visible,
		ref = ref2,
		[React.Change.AbsoluteSize] = chatWindowReport,
		[React.Change.AbsolutePosition] = chatWindowReport2,
		[React.Event.MouseEnter] = props.onHovered,
		[React.Event.MouseLeave] = props.onUnhovered,
	}, {
		bottomCorner = React.createElement("UICorner", {
			BottomLeftRadius = UDim.new(0, LayoutConstants.PanelBottomCornerRadius),
			BottomRightRadius = UDim.new(0, LayoutConstants.PanelBottomCornerRadius),
			TopLeftRadius = UDim.new(0, 0),
			TopRightRadius = UDim.new(0, 0),
		}),
		layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		SearchContainer = React.createElement(View, {
			Name = "SearchContainer",
			tag = "padding-small",
			BorderSizePixel = 0,
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, size_1200),
			Visible = not result3,
		}, {
			SearchContent = React.createElement("Frame", {
				Name = "SearchContent",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(-1, -1),
				Size = UDim2.new(1, 2, 1, 2),
			}, {
				SearchField = React.createElement(View, {
					Name = "SearchField",
					tag = "row align-y-center items-center gap-small padding-x-medium radius-circle clip",
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(1, 1),
					Size = UDim2.new(1, -2, 0, tokens.Size.Size_800),
					stroke = {
						Color = tokens.Color.Stroke.Default.Color3,
						Transparency = transparency,
						Thickness = tokens.Stroke.Standard,
					},
				}, {
					SearchIcon = React.createElement(Icon, {
						LayoutOrder = 1,
						name = IconName.MagnifyingGlass,
						size = IconSize.Small,
						style = getColorStyle(tokens.Color.Content.Default.Color3, mergedTransparency), -- inferred equivalent call
					}),
					SearchBox = React.createElement("TextBox", {
						Name = "FriendsChatConversationListSearchBox",
						BackgroundTransparency = 1,
						SelectionImageObject = selectionImageObject,
						ClearTextOnFocus = false,
						ClipsDescendants = true,
						FontFace = normalizeFontFace(tokens.Typography.BodySmall.Font),
						LineHeight = tokens.Typography.BodySmall.LineHeight,
						LayoutOrder = 2,
						PlaceholderColor3 = tokens.Color.Content.Muted.Color3,
						PlaceholderText = v5.searchPlaceholder,
						Size = UDim2.new(0, 0, 1, 0),
						Text = text,
						TextColor3 = tokens.Color.Content.Emphasis.Color3,
						TextSize = tokens.Typography.BodySmall.FontSize,
						TextTransparency = textTransparency2,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						[React.Event.Focused] = callback,
						[React.Event.FocusLost] = callback2,
						[React.Change.Text] = callback5,
					}, {
						Flex = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
					}),
					ClearButton = if hasSearchText
						then React.createElement(View, {
							Name = "FriendsChatConversationListSearchClear",
							LayoutOrder = 3,
							tag = "auto-xy",
							onActivated = onActivated2,
						}, {
							Icon = React.createElement(Icon, {
								name = IconName.CircleX,
								size = IconSize.Small,
								style = getColorStyle(tokens.Color.Content.Default.Color3, mergedTransparency), -- inferred equivalent call
							}),
						})
						else nil,
				}),
			}),
		}),

		ListArea = React.createElement(View, {
			Name = "ListArea",
			BorderSizePixel = 0,
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 1, if result3 then 0 else -size_1200),
		}, {
			ListContent = React.createElement("CanvasGroup", {
				Name = "ListContent",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				GroupTransparency = transparencyOrBindingValue,
				Size = UDim2.fromScale(1, 1),
			}, {
				ListWrapper = React.createElement("Frame", {
					Name = "FriendsChatConversationListWrapper",
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = 1,
					Size = UDim2.fromScale(1, 1),
					ref = ref,
				}, { List = list }),
				Status = text2 ~= nil and not flag2 and React.createElement(
					View,
					{
						tag = "col align-x-center align-y-center gap-small size-full padding-large",
						BorderSizePixel = 0,
						LayoutOrder = 2,
					},
					{
						Message = React.createElement(Text, {
							tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-center content-default",
							Text = text2,
							textStyle = getColorStyle( -- inferred equivalent call
								tokens.Color.Content.Default.Color3,
								getTextTransparency(textTransparency, tokens.Color.Content.Default.Transparency) -- inferred equivalent call
							),
						}),

						Retry = shouldOfferRetry and React.createElement(IconButton, {
							icon = IconName.ArrowSpinClockwise,
							onActivated = conversationListPagination.retryInitialFetch,
							size = InputSize.Small,
							variant = ButtonVariant.Standard,
						}) or nil,
					}
				) or nil,
			}),
		}),
	})

	return element
end

return React.memo(FriendsChatConversationList)