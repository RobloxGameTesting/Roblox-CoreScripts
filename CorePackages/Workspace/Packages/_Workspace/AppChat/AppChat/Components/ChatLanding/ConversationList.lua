local IXPService = game:GetService("IXPService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatPerfExperimentation = require(parent.SocialExperiments).AppChatPerfExperimentation
local AppNavBar = require(parent.AppNavBar)
local VisibilityControl = AppNavBar.VisibilityControl
local AppPage = require(parent.RobloxAppEnums).AppPage
local BidirectionalFlatList = require(parent.VirtualizedList).BidirectionalFlatList
local coreGui = require(parent.ReactFocusNavigation).EngineInterface.CoreGui
local Cryo = require(parent.Cryo)
local FocusNavigationService = require(parent.ReactFocusNavigation).FocusNavigationService
local memoize = require(parent.AppCommonLib).memoize
local React = require(parent.React)
local Roact = require(parent.Roact)
local Promise = require(parent.Promise)
local SharedFlags = require(parent.SharedFlags)
local Signal = require(parent.AppCommonLib).Signal
local SocialCarousel = require(parent.SocialCarousel)
local SocialExperiments = require(parent.SocialExperiments)
local withStyle = require(parent.UIBlox).Style.withStyle

local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)
local createScrollIntervalTracker = require(AppChat.Telemetry.createScrollIntervalTracker)

local Constants = SocialCarousel.Constants
local Enums = SocialCarousel.Enums

local SquadQuickStartExperimentation = SocialExperiments.SquadQuickStartExperimentation

local ChatLandingModalContainer = require(script.Parent.ChatLandingModal.ChatLandingModalContainer)
local ConversationRow = require(script.Parent.ConversationRow)
local ConversationGroupsEntryContainer = require(script.Parent.ConversationGroupsEntryContainer)
local PartyQuickStartContainer = require(script.Parent.PartyQuickStartContainer)
local defineFastInt = game:DefineFastInt("AppChatChatLandingInitialFetchLimit", 5)
local FFlagAppIaScrollAway = SharedFlags.FFlagAppIaScrollAway
local FFlagEnableScrollAwayContentScrollableFix = SharedFlags.FFlagEnableScrollAwayContentScrollableFix

local defineFastInt2 = game:DefineFastInt("AppChatChatLandingInitialFetchMinimumConversations", 30)

local FFlagAppChatRemoveConversationListDividerIxpEnabled = require(AppChat.Flags.FFlagAppChatRemoveConversationListDividerIxpEnabled)

local FStringAppChatRemoveConversationListDividerIxpLayer = require(AppChat.Flags.FStringAppChatRemoveConversationListDividerIxpLayer)
local FFlagAppChatReactionsIxpEnabled = require(AppChat.Flags.FFlagAppChatReactionsIxpEnabled)
local logReactionsIxpExposure = require(AppChat.Utils.logReactionsIxpExposure)
local FFlagAppChatTimestampInSubtitleIxpEnabled = require(AppChat.Flags.FFlagAppChatTimestampInSubtitleIxpEnabled)
local FStringAppChatTimestampInSubtitleIxpLayer = require(AppChat.Flags.FStringAppChatTimestampInSubtitleIxpLayer)

local windowSize = game:DefineFastInt("AppChatPerfChatLandingPaginationWindowSize", 2)

local initialNumToRender = game:DefineFastInt("AppChatPerfChatLandingPaginationInitialRender", 8)

local defineFastInt3 = game:DefineFastInt("AppChatPerfChatLandingPaginationOnStartReachedUnits", 1)

local defineFastInt4 = game:DefineFastInt("AppChatPerfChatLandingPaginationOnEndReachedUnits", 10)

local PartyPageCarouselExperimentation = require(parent.SocialExperiments).PartyPageCarouselExperimentation

local result = require(script.Parent.Logger):new(script.Name)

local FFlagAppChatConsoleFocusFixes = require(AppChat.Flags.FFlagAppChatConsoleFocusFixes)

local ConversationList = Roact.PureComponent:extend("ConversationList")

ConversationList.defaultProps = {
	focusIndex = 1,
	focusLock = {},
	itemList = {},
	loadNext = nil,
	loadPrevious = nil,
	onActivated = nil,
	navigateToQuickStartSquadInviteFriends = function() end,
	navigateToSquadLobby = function() end,
	isDebugEnabled = false,
	Size = UDim2.fromScale(1, 1),
	LayoutOrder = 1,
	onScrollUpdate = function() end,
	entryHeight = 64,
	shouldShowPhoneVerificationUpsell = false,
	shouldShowUnfilteredAccessFtux = false,
	shouldShowPartyUpsellFtux = false,
	dismissUnfilteredThreadsFtux = function() end,
	canvasTopPadding = if FFlagAppIaScrollAway then 0 else nil,
	fireConversationImpressionEvent = function() end,
	isPartyQuickStartEnabled = false,
	fireConversationClickedEvent = function() end,
	canAccessParty = false,
}

local function getIsSquadEnabledForRows(props): boolean -- 1 equivalent call inferred from this helper
	return props.canAccessParty == true
end

function ConversationList:init()
	ConversationList.ENTRY_HEIGHT = self.props.entryHeight

	if FFlagAppChatPerfTracking then
		self.scrollIntervalTracker = nil
	end
	self.scrollViewPositionChangedSignal = Signal.new()
	self.unifiedLogging = {
		appPage = AppPage.Chat,
		impressionTag = if self.props.isInExperience
			then Constants.ANALYTICS.SRC.PARTY_PAGE_IN_EXP
			else Constants.ANALYTICS.SRC.PARTY_PAGE_UA,
		scrollViewPositionChangedSignal = self.scrollViewPositionChangedSignal,
		sortId = 0,
		sortIndex = 1,
	}

	function self.onScrollUpdate(scrollingFrame)
		if FFlagAppChatPerfTracking and self.scrollIntervalTracker then
			self.scrollIntervalTracker.onScrollTick()
		end

		self.currentAnchor = math.floor(scrollingFrame.CanvasPosition.Y / 64)
		self.scrollViewPositionChangedSignal:fire()

		self.props.onScrollUpdate(scrollingFrame)
	end

	if FFlagAppIaScrollAway and FFlagEnableScrollAwayContentScrollableFix then
		self.lastContentHeight = 0
		function self.onViewportAbsoluteSizeChange(guiObject)
			VisibilityControl.setContentScrollable(self.lastContentHeight > guiObject.AbsoluteSize.Y)
		end
	end

	self.focusLock = self.props.focusLock

	if PartyPageCarouselExperimentation.getPartyPageCarouselEnabled() then
		function self.navigateToConversationFromSocialCarousel(p)
			self.props.navigateToConversationFromUserId(p.id)
		end
	end

	function self.identifier(p)
		if not p then
			return nil
		end

		return p.id .. tostring(p.unixTime)
	end

	local memoize2 = memoize(function()
		return {
			{
				tileGroup = Enums.TileGroup.StartSquad,
				onActivated = self.props.navigateToQuickStartSquadInviteFriends,
			},
			{
				tileGroup = Enums.TileGroup.FriendsList,
				onActivated = self.navigateToConversationFromSocialCarousel,
			},
		}
	end)

	function self.isPartyQuickStartEnabled()
		return self.props.isPartyQuickStartEnabled
	end

	function self.renderItem(p, _)
		local item = p.item

		if item.isChatLandingModal then
			return Roact.createElement(ChatLandingModalContainer, {})
		end

		if item.isGroupLink then
			return Roact.createElement(ConversationGroupsEntryContainer, {
				entryHeight = self.ENTRY_HEIGHT,
			})
		end

		if self.isPartyQuickStartEnabled() and item.isQuickStartLink then
			return Roact.createElement(PartyQuickStartContainer, { entryHeight = self.ENTRY_HEIGHT })
		end

		if PartyPageCarouselExperimentation.getPartyPageCarouselEnabled() and item.isSocialCarousel then
			return React.createElement(SocialCarousel.Entry, {
				customTileList = memoize2(),
				roduxKey = "ChatAppReducer",
				hideCarouselHeader = true,
				source = if self.props.isInExperience
					then Constants.ANALYTICS.SRC.PARTY_PAGE_IN_EXP
					else Constants.ANALYTICS.SRC.PARTY_PAGE_UA,
				unifiedLogging = self.unifiedLogging,
			})
		end

		if FFlagAppIaScrollAway and item.isCanvasTopPadding then
			return Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, item.height),
				BackgroundTransparency = 1,
			})
		end

		if FFlagAppChatConsoleFocusFixes and item.isCanvasBottomPadding then
			return Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, item.height),
				BackgroundTransparency = 1,
			})
		end

		return React.createElement(ConversationRow, {
			entryHeight = self.ENTRY_HEIGHT,
			conversationId = tostring(item.id),
			isSquadEnabled = getIsSquadEnabledForRows(self.props), -- inferred equivalent call
			isWideMode = self.props.isWideMode,
			onActivated = self.props.onActivated,
			onSquadJoinButtonActivated = self.props.navigateToSquadLobby,
			key = "ConversationEntry" .. tostring(item.id),
			fireImpressionEvent = self.props.fireConversationImpressionEvent,
			fireClickEvent = self.props.fireConversationClickedEvent,
			localUserId = self.props.localUserId,
			debugCellValue = if self.props.isDebugEnabled then tostring(item.id) else nil,
		})
	end
	self.ref = if FFlagAppChatConsoleFocusFixes and self.props.listRef then self.props.listRef else Roact.createRef()
	self.viewRef = Roact.createRef()
	self.initialFetchesAttempted = 0
	self.focusNavigationService = FocusNavigationService.new(coreGui)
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

	AppChatPerfExperimentation.logExposure()
	PartyPageCarouselExperimentation.logExposure()
	SquadQuickStartExperimentation.logExposure()

	if FFlagAppChatRemoveConversationListDividerIxpEnabled then
		IXPService:LogFlagLinkedUserLayerExposure(FStringAppChatRemoveConversationListDividerIxpLayer)
	end

	if FFlagAppChatReactionsIxpEnabled then
		logReactionsIxpExposure()
	end

	if FFlagAppChatTimestampInSubtitleIxpEnabled and game:GetEngineFeature("EnableLogFlagLinkedUserLayerExposure") then
		IXPService:LogFlagLinkedUserLayerExposure(FStringAppChatTimestampInSubtitleIxpLayer)
	end
end

function ConversationList:didMount()
	if FFlagAppChatPerfTracking and self.getScrollRef then
		local scrollRef = self.getScrollRef()
		if scrollRef ~= nil then
			self.scrollIntervalTracker = createScrollIntervalTracker(
				AppChatPerfTracker.Events.ScrollConversationList,
				scrollRef
			)
		end
	end
	local scrollRef = self.getScrollRef()
	if scrollRef ~= nil then
		scrollRef.Selectable = false
	end
end

function ConversationList:willUnmount()
	if FFlagAppChatPerfTracking and self.scrollIntervalTracker then
		self.scrollIntervalTracker.cleanup()
	end
	if FFlagAppIaScrollAway and FFlagEnableScrollAwayContentScrollableFix then
		VisibilityControl.setContentScrollable(true)
	end
	self.focusNavigationService:teardown()
end

function ConversationList:willUpdate(data, _)
	if data.filterText and data.filterText ~= "" and data.filterText ~= self.props.filterText then
		self.focusLock = data.filterText
	elseif
		data.itemList[1]
		and self.props.itemList[1]
		and data.itemList[1].id ~= self.props.itemList[1].id
		and self.currentAnchor == 1
	then
		self.focusLock = {}
	end

	if
		data.itemList
		and self.props.itemList ~= data.itemList
		and self.initialFetchesAttempted < defineFastInt
		and #data.itemList < defineFastInt2
	then
		self.initialFetchesAttempted += 1
		result:info(
			"Loading more conversations because the list (count: {} out of {}) is not enough (attempt {} out of {})",
			#data.itemList,
			defineFastInt2,
			self.initialFetchesAttempted,
			defineFastInt
		)
		self.props.loadNext()
	end
	if data.entryHeight ~= self.props.entryHeight then
		ConversationList.ENTRY_HEIGHT = data.entryHeight
	end
end

function ConversationList:render()
	local itemList = self.props.itemList

	local flag = self.props.filterText == "" or self.props.filterText == nil
	local showGroupsLink = self.props.showGroupsLink

	if flag and showGroupsLink then
		itemList = Cryo.List.join({
			{
				id = "ConversationGroupsEntryContainer",
				isGroupLink = true,
			},
		}, itemList)
	end

	if not PartyPageCarouselExperimentation.getPartyPageCarouselEnabled() and self.isPartyQuickStartEnabled() then
		itemList = Cryo.List.join({
			{
				id = "PartyQuickStartContainer",
				isQuickStartLink = true,
			},
		}, itemList)
	end

	if flag then
		if
			self.isPartyQuickStartEnabled()
			and PartyPageCarouselExperimentation.getPartyPageCarouselEnabled()
			and (self.props.isWideMode or not self.props.isInExperience)
		then
			itemList = Cryo.List.join({
				{
					id = "SocialCarousel",
					isSocialCarousel = true,
				},
			}, itemList)
		end

		itemList = Cryo.List.join({
			{
				id = "UnfilteredThreadsFtux",
				isChatLandingModal = true,
			},
		}, itemList)
	end

	if FFlagAppIaScrollAway and self.props.canvasTopPadding > 0 then
		itemList = Cryo.List.join({
			{
				id = "CanvasTopPadding",
				isCanvasTopPadding = true,
				height = self.props.canvasTopPadding,
			},
		}, itemList)
	end

	if FFlagAppChatConsoleFocusFixes and (self.props.canvasBottomPadding or 0) > 0 then
		itemList = Cryo.List.join(itemList, {
			{
				id = "CanvasBottomPadding",
				isCanvasBottomPadding = true,
				height = self.props.canvasBottomPadding,
			},
		})
	end

	local fn = if FFlagAppIaScrollAway
		then function(_, index)
			local length, offset

			if self.props.canvasTopPadding > 0 then
				if index == 1 then
					length = self.props.canvasTopPadding
					offset = 0
				else
					length = self.ENTRY_HEIGHT
					offset = self.props.canvasTopPadding + self.ENTRY_HEIGHT * (index - 2)
				end
			else
				length = self.ENTRY_HEIGHT
				offset = self.ENTRY_HEIGHT * (index - 1)
			end
			return {
				length = length,
				offset = offset,
				index = index,
			}
		end
		else nil

	local function renderScroller(p)
		local transparency
		if self.props.pageBackgroundTransparency ~= nil then
			transparency = self.props.pageBackgroundTransparency
		else
			transparency = p.Tokens.Color.None.Transparency
		end
		return Roact.createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				Size = self.props.Size,
				[Roact.Ref] = self.viewRef,
				[Roact.Change.AbsoluteSize] = if FFlagAppIaScrollAway and FFlagEnableScrollAwayContentScrollableFix
					then self.onViewportAbsoluteSizeChange
					else nil,
			},
			{
				scroller = Roact.createElement(BidirectionalFlatList, {
					data = itemList,
					renderItem = self.renderItem,
					getItemLayout = if FFlagAppIaScrollAway
						then fn
						else function(_, index)
							return {
								length = self.ENTRY_HEIGHT,
								offset = self.ENTRY_HEIGHT * (index - 1),
								index = index,
							}
						end,
					style = {
						BackgroundColor3 = p.Theme.BackgroundDefault.Color,
						BackgroundTransparency = transparency,
						ScrollBarThickness = 0,
						BorderSizePixel = 0,
					},
					contentContainerStyle = {
						BackgroundColor3 = p.Theme.BackgroundDefault.Color,
						BackgroundTransparency = transparency,
						BorderSizePixel = 0,
					},

					windowSize = windowSize,
					initialNumToRender = initialNumToRender,
					onScroll = self.onScrollUpdate,
					onContentSizeChange = function(_, lastContentHeight)
						local current = self.viewRef.current
						if current then
							result:debug(
								"onContentSizeChange - Window height: {} vs Content height: {}",
								current.AbsoluteSize.Y,
								lastContentHeight
							)
							if FFlagAppIaScrollAway and FFlagEnableScrollAwayContentScrollableFix then
								self.lastContentHeight = lastContentHeight
								self.onViewportAbsoluteSizeChange(current)
							end
							if lastContentHeight <= current.AbsoluteSize.Y then
								result:info("Not enough content to fill the view, loading more conversations")
								self.props.loadNext()
							end
						end
					end,
					onEndReached = function()
						result:debug("onEndReached - Loading more conversations")
						self.props.loadNext()
						return Promise.resolve()
					end,
					onStartReached = function()
						result:debug("onStartReached - Loading previous conversations")
						if self.props.loadPrevious then
							self.props.loadPrevious()
						end
						return Promise.resolve()
					end,
					AutomaticCanvasSize = Enum.AutomaticSize.XY,
					CanvasSize = UDim2.fromScale(0, 0),
					onEndReachedThreshold = self.ENTRY_HEIGHT * defineFastInt4,
					onStartReachedThreshold = self.ENTRY_HEIGHT * defineFastInt3,
					compareItemData = function(a, b): boolean
						return a.id == b.id
					end,
					[Roact.Ref] = self.ref,
					autoscrollToTopThreshold = 33,
					enableAutoscrollToTop = true,
					scrollEnabled = if FFlagAppChatConsoleFocusFixes then self.props.scrollEnabled else nil,
				}),
			}
		)
	end

	return withStyle(function(p)
		if #itemList == 0 then
			return Roact.createElement("Frame", {
				Size = self.props.Size,
				BackgroundColor3 = p.Theme.BackgroundDefault.Color,
				BackgroundTransparency = if self.props.pageBackgroundTransparency ~= nil
					then self.props.pageBackgroundTransparency
					else p.Tokens.Color.None.Transparency,
				BorderSizePixel = 0,
				LayoutOrder = self.props.LayoutOrder,
			})
		end
		return renderScroller(p)
	end)
end

return ConversationList