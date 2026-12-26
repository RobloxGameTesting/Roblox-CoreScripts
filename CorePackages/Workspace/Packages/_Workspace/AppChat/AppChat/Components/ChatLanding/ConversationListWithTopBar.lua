local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local HttpService = game:GetService("HttpService")

local Cryo = require(parent.Cryo)
local Roact = require(parent.Roact)
local React = require(parent.React)
local RoactPaginator = require(AppChat.SocialLibraries).RoactPaginator
local searchFilterPredicate = require(AppChat.SocialLibraries).Utils.searchFilterPredicate
local memoize = require(parent.AppCommonLib).memoize

local withAnalytics = require(AppChat.LegacyAnalytics.withAnalytics)
local withTelemetry = require(AppChat.Telemetry.withTelemetry)

local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)

local ChatLanding = script:FindFirstAncestor("ChatLanding")
local ChatLandingTelemetryEvents = require(ChatLanding.ChatLandingTelemetryEvents)
local ChatLandingTelemetryLayer = require(AppChat.Telemetry.Layers.ChatLandingTelemetryLayer)
local Display = require(parent.Display)
local useSignalState = require(parent.SignalsReact).useSignalState
local Responsive = require(parent.Responsive)
local useAnimateScrollViewToSelection = require(parent.AppBlox).useAnimateScrollViewToSelection

local SharedFlags = require(parent.SharedFlags)
local FFlagAppIaScrollAway = SharedFlags.FFlagAppIaScrollAway
local FFlagEnableStickyShortcutBarOnAllPlatforms = SharedFlags.FFlagEnableStickyShortcutBarOnAllPlatforms

local getShortcutBarStatusStore =
	if FFlagEnableStickyShortcutBarOnAllPlatforms then require(parent.AppShortcutBar).GetShortcutBarStatusStore else nil

local PartyPageCarouselExperimentation = require(parent.SocialExperiments).PartyPageCarouselExperimentation

local FFlagAppChatConsoleFocusFixes = require(AppChat.Flags.FFlagAppChatConsoleFocusFixes)
local FFlagAppChatKeepConversationListScrollOnVR = require(AppChat.Flags.FFlagAppChatKeepConversationListScrollOnVR)
local FFlagAppChatUseViewRecyclerConversationList = require(AppChat.Flags.FFlagAppChatUseViewRecyclerConversationList)

local ConversationListWithTopBar = Roact.PureComponent:extend("ConversationListWithTopBar")

local ConversationList = require(script.Parent.ConversationList)
local SearchLoading = require(script.Parent.SearchLoading)
local SearchNoResults = require(script.Parent.SearchNoResults)
local done = false
local conversationListViewRecycler

local function getConversationListViewRecycler() -- 1 equivalent call inferred from this helper
	if done then
		return conversationListViewRecycler
	end

	done = true
	local success, result = pcall(function()
		return require(script.Parent.ConversationListViewRecycler)
	end)
	if success then
		conversationListViewRecycler = result
	end

	return conversationListViewRecycler
end

ConversationListWithTopBar.defaultProps = {
	filterText = nil,
	isDebugEnabled = false,
	itemList = {},
	navigateToSquadLobby = function() end,
	topBarHeight = 0,
	entryHeight = 64,
	canvasTopPadding = if FFlagAppIaScrollAway then 0 else nil,
	canAccessParty = false,
	isPartyQuickStartEnabled = false,
	isSearchActive = false,
}

function ConversationListWithTopBar.getDerivedStateFromProps(data)
	local filterText = data.filterText
	local itemList = data.itemList

	if data.isSearchActive then
		return { filteredItemList = itemList }
	end

	return {
		filteredItemList = Cryo.List.filterMap(itemList, function(item)
			local title = item.title

			if searchFilterPredicate(filterText, title) then
				return item
			end

			return nil
		end),
	}
end

function ConversationListWithTopBar:init()
	function self.showErrorToast(toastTitle)
		self.props.navigateToToast({
			toastProps = {
				toastContent = { toastTitle = toastTitle },
			},
		})
	end

	function self.reportAnalytics(object)
		if not self.props.conversationsIsFetching and not self.props.oldestConversationIsFetched then
			object:userFetchedOlderConversations(self.props.localUserId)
		end
	end

	self.loadNext = memoize(function(p)
		return function(p2)
			if self.props[RoactPaginator.loadNext] then
				self.reportAnalytics(p)
				if FFlagAppChatPerfTracking then
					AppChatPerfTracker.start(AppChatPerfTracker.Events.PaginationConversationList)
				end
				self.props[RoactPaginator.loadNext](p2)
			end
		end
	end)

	self.isFiltered = self.props.filterText and self.props.filterText:match("%S")

	self.indexOfList = memoize(function(p, p2): number?
		local index = table.find(
			Cryo.List.map(p, function(p)
				return p.id
			end),
			p2
		)
		if index then
			return index
		end
		return 0
	end)

	function self.formatParticipantIds(options)
		local filteredMap = Cryo.List.filterMap(options or {}, function(option): number?
			if not option.id then
				return nil
			end
			return tonumber(option.id)
		end)

		local success, result = pcall(function()
			return HttpService:JSONEncode(filteredMap)
		end)
		return if success then result else "[]"
	end

	function self.fireClickEvent(data, p, osaImpressionId)
		local id = data.id
		p.emit(ChatLandingTelemetryEvents.ConversationClicked, {
			isFiltered = self.isFiltered ~= nil,
			conversationListCount = #self.state.filteredItemList,
			selectedConversationId = id,
			selectedIndex = self.indexOfList(self.state.filteredItemList, id),
			hasUnreadMessages = data.hasUnreadMessages,
			selectedConversationModerationType = if data then data.moderationType else nil,
			selectedConversationUserPendingStatus = if data then data.userPendingStatus else nil,
			participantUserIds = self.formatParticipantIds(data.participants),
			osaAcknowledgementStatus = data.osaAcknowledgementStatus,
			osaImpressionId = osaImpressionId,
		})
		p.emit(ChatLandingTelemetryEvents.ConversationClickedIndexStat, {
			statValue = self.indexOfList(self.state.filteredItemList, id) or 0,
		})
	end

	self.fireConversationImpressionEvent = memoize(function(p)
		return function(data)
			local id = data.id

			p.emit(ChatLandingTelemetryEvents.ConversationCellRendered, {
				isFiltered = self.isFiltered ~= nil,
				conversationListCount = #self.state.filteredItemList,
				selectedConversationId = id,
				selectedIndex = self.indexOfList(self.state.filteredItemList, id),
				hasUnreadMessages = data.hasUnreadMessages,
				selectedConversationModerationType = data.moderationType,
				selectedConversationUserPendingStatus = data.userPendingStatus,
				participantUserIds = self.formatParticipantIds(data.participants),
				osaAcknowledgementStatus = data.osaAcknowledgementStatus,
			})
			p.emit(ChatLandingTelemetryEvents.ConversationCellRenderedIndexStat, {
				statValue = self.indexOfList(self.state.filteredItemList, id) or 0,
			})
		end
	end)

	function self.onActivated(p)
		if FFlagAppChatPerfTracking then
			AppChatPerfTracker.start(AppChatPerfTracker.Events.ChatConversationTTI, {
				conversationId = tostring(p.id),
			})
		end
		self.props.navigateToConversation(p.id)
	end
end

function ConversationListWithTopBar:render()
	return withAnalytics(function(p)
		return withTelemetry(ChatLandingTelemetryLayer.Context)(function(p2)
			local match = self.props.filterText and self.props.filterText:match("%S")

			local isShortcutBarVisible
			if FFlagEnableStickyShortcutBarOnAllPlatforms then
				isShortcutBarVisible = self.props.isShortcutBarVisible
			else
				isShortcutBarVisible = false
			end

			local props = {
				Size = UDim2.fromScale(1, 1),
				itemList = match and self.state.filteredItemList or self.props.itemList,
				loadNext = self.loadNext(p),
				isDebugEnabled = self.props.isDebugEnabled,
				isWideMode = self.props.isWideMode,
				filterText = self.props.filterText,
				onActivated = self.onActivated,
				entryHeight = self.props.entryHeight,
				navigateToSquadLobby = self.props.navigateToSquadLobby,
				isInExperience = self.props.isInExperience,
				localUserId = self.props.localUserId,
				navigateToConversationFromUserId = if PartyPageCarouselExperimentation.getPartyPageCarouselEnabled()
					then self.props.navigateToConversationFromUserId
					else nil,

				navigateToQuickStartSquadInviteFriends = if PartyPageCarouselExperimentation.getPartyPageCarouselEnabled()
					then self.props.navigateToQuickStartSquadInviteFriends
					else nil,

				shouldShowPhoneVerificationUpsell = self.props.shouldShowPhoneVerificationUpsell,
				shouldShowUnfilteredAccessFtux = self.props.shouldShowUnfilteredAccessFtux,
				shouldShowPartyUpsellFtux = self.props.shouldShowPartyUpsellFtux,
				dismissUnfilteredThreadsFtux = self.props.dismissUnfilteredThreadsFtux,
				showGroupsLink = self.props.showGroupsLink,
				listRef = if FFlagAppChatConsoleFocusFixes then self.props.listRef else nil,
				canvasTopPadding = if FFlagAppIaScrollAway then self.props.canvasTopPadding else nil,
				pageBackgroundTransparency = self.props.pageBackgroundTransparency,
				canvasBottomPadding = if FFlagAppChatConsoleFocusFixes and not self.props.isInExperience and (not FFlagEnableStickyShortcutBarOnAllPlatforms or not isShortcutBarVisible)
					then self.props.deviceSafePadding.bottom
					else nil,

				scrollEnabled = if FFlagAppChatConsoleFocusFixes then self.props.scrollEnabled else nil,
				fireConversationImpressionEvent = self.fireConversationImpressionEvent(p2),
				isPartyQuickStartEnabled = self.props.isPartyQuickStartEnabled,
				fireConversationClickedEvent = self.fireClickEvent,
				canAccessParty = self.props.canAccessParty,
			}

			if FFlagAppChatUseViewRecyclerConversationList then
				props.isLoadingNext = self.props.conversationsIsFetching
				props.isLoadingPrevious = self.props.conversationsIsFetching
				props.oldestConversationIsFetched = self.props.oldestConversationIsFetched
			end

			local v = ConversationList
			if FFlagAppChatUseViewRecyclerConversationList then
				v = getConversationListViewRecycler() or ConversationList -- inferred equivalent call
			end
			local conversationList = Roact.createElement(v, props)

			if self.props.isSearchActive and self.props.isSearchAwaitingResults and #self.props.itemList == 0 then
				conversationList = Roact.createElement(SearchLoading, {
					entryHeight = self.props.entryHeight,
					topPadding = self.props.canvasTopPadding,
				})
			elseif
				self.props.isSearchActive
				and not self.props.isSearchAwaitingResults
				and #self.props.itemList == 0
				and self.props.oldestConversationIsFetched
			then
				conversationList = Roact.createElement(SearchNoResults, {
					topPadding = self.props.canvasTopPadding,
				})
			end

			return Roact.createElement("Frame", {
				Size = if FFlagAppChatConsoleFocusFixes and not self.props.isInExperience and (not FFlagEnableStickyShortcutBarOnAllPlatforms or not isShortcutBarVisible)
					then UDim2.new(1, 0, 1, self.props.deviceSafePadding.bottom)
					else UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, { conversationList = conversationList })
		end)
	end)
end

function ConversationListWithTopBar:didMount()
	self.isMounted = true
end

function ConversationListWithTopBar:didUpdate(p)
	if FFlagAppChatPerfTracking and #self.props.itemList > #p.itemList then
		AppChatPerfTracker.finish(AppChatPerfTracker.Events.PaginationConversationList)
	end
end

function ConversationListWithTopBar:willUnmount()
	self.isMounted = false
end

local function ConversationListWithTopBarFunctional(p)
	local deviceSafePadding = useSignalState(Display.GetDisplayStore().getDeviceSafePadding)
	local state, setState = React.useState(nil)
	local ref = React.useRef(nil)
	local isDirectional = Responsive.useLastInput() == Responsive.Input.Directional

	local isSpatial = if FFlagAppChatKeepConversationListScrollOnVR then Responsive.useIsSpatial() else false

	React.useLayoutEffect(function()
		local nativeRef = ref.current
			and ref.current._listRef._scrollRef.getNativeScrollRef()
			and ref.current._listRef._scrollRef.getNativeScrollRef()._nativeRef
		setState(nativeRef)
	end)

	useAnimateScrollViewToSelection(state, 0.2)

	local signalState
	if FFlagEnableStickyShortcutBarOnAllPlatforms then
		signalState = useSignalState(getShortcutBarStatusStore(false).getShortcutBarVisible)
	else
		signalState = false
	end

	local clone = table.clone(p)
	clone.deviceSafePadding = deviceSafePadding
	clone.listRef = ref
	clone.scrollEnabled = not isDirectional or state == nil or state.current == nil
	if isSpatial then
		clone.scrollEnabled = true
	end
	if FFlagEnableStickyShortcutBarOnAllPlatforms then
		clone.isShortcutBarVisible = signalState
	else
		clone.isShortcutBarVisible = nil
	end

	return React.createElement(ConversationListWithTopBar, clone)
end

if FFlagAppChatConsoleFocusFixes then
	return ConversationListWithTopBarFunctional
end
return ConversationListWithTopBar