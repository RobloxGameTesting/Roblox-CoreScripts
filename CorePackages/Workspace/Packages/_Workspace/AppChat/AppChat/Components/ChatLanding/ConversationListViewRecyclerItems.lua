local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local SocialCarousel = require(parent.SocialCarousel)
local ViewRecycler = require(parent.ViewRecycler)

local ChatLandingModalContainer = require(script.Parent.ChatLandingModal.ChatLandingModalContainer)
local ConversationGroupsEntryContainer = require(script.Parent.ConversationGroupsEntryContainer)
local ConversationListItemKind = require(script.Parent.ConversationListItemKind)
local ConversationListTrailingItems = require(script.Parent.ConversationListTrailingItems)
local ConversationRow = require(script.Parent.ConversationRow.ConversationRow)
local ConversationRowBindingHost = require(script.Parent.ConversationRow.ConversationRowBindingHost)
local useMarkedRowRef = require(script.Parent.ConversationRow.useMarkedRowRef)
local PartyQuickStartContainer = require(script.Parent.PartyQuickStartContainer)
local useChatPagePadding = require(AppChat.Contexts.ChatPagePadding.useChatPagePadding)

local FFlagAppChatUseBindingViewRecyclerConversationRow = require(AppChat.Flags.FFlagAppChatUseBindingViewRecyclerConversationRow)
local FFlagFriendsChatSuggestedUsers = require(parent.SharedFlags).FFlagFriendsChatSuggestedUsers

local Constants = SocialCarousel.Constants
local Text = Foundation.Text
local View = Foundation.View
local v = { readiness = ViewRecycler.RecyclableViewReadiness.ReadyOnCommit }

local function selectCanvasSize(itemSignal): UDim2
	return UDim2.new(1, 0, 0, itemSignal.height)
end

local function selectCanvasBackgroundStyle(itemSignal) -- 1 equivalent call inferred from this helper
	return itemSignal.backgroundStyle
end

local function CanvasPaddingItemView(props)
	local size = SignalsReact.useSignalBinding(function(p)
		return selectCanvasSize(props.itemSignal(p))
	end)
	local backgroundStyle = SignalsReact.useSignalBinding(function(p)
		return selectCanvasBackgroundStyle(props.itemSignal(p)) -- inferred equivalent call
	end)
	return React.createElement(View, {
		Size = size,
		backgroundStyle = backgroundStyle,
		BorderSizePixel = 0,
	})
end

local function ChatLandingModalItemView(_)
	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, {
		ChatLandingModal = React.createElement(ChatLandingModalContainer),
	})
end

local function StatefulConversationItemView(props)
	local signalState = SignalsReact.useSignalState(props.itemSignal)
	local signalState2 = SignalsReact.useSignalState(signalState.presentationSignal)
	local ref = useMarkedRowRef(props.itemSignal)

	return React.createElement(ConversationRow, {
		ref = ref,
		conversationId = signalState.id,
		entryHeight = signalState2.entryHeight,
		isSquadEnabled = signalState2.isSquadEnabled,
		isWideMode = signalState2.isWideMode,
		onActivated = signalState2.onActivated,
		onSquadJoinButtonActivated = signalState2.onSquadJoinButtonActivated,
		fireImpressionEvent = signalState2.fireImpressionEvent,
		fireClickEvent = signalState2.fireClickEvent,
		showBackground = signalState2.showBackground,
		localUserId = signalState2.localUserId,
		debugCellValue = if signalState2.isDebugEnabled then signalState.id else nil,
		hideDivider = signalState.hideDivider,
	})
end

local function BindingConversationItemView(props)
	return React.createElement(ConversationRowBindingHost, { itemSignal = props.itemSignal })
end

local function GroupLinkItemView(props)
	local signalState = SignalsReact.useSignalState(props.itemSignal)
	return React.createElement(ConversationGroupsEntryContainer, {
		entryHeight = signalState.entryHeight,
	})
end

local function QuickStartItemView(props)
	local signalState = SignalsReact.useSignalState(props.itemSignal)
	return React.createElement(PartyQuickStartContainer, { entryHeight = signalState.entryHeight })
end

local function SocialCarouselItemView(props)
	local signalState = SignalsReact.useSignalState(props.itemSignal)
	return React.createElement(SocialCarousel.Entry, {
		customTileList = signalState.customTileList,
		roduxKey = "ChatAppReducer",
		hideCarouselHeader = true,
		source = if signalState.isInExperience
			then Constants.ANALYTICS.SRC.PARTY_PAGE_IN_EXP
			else Constants.ANALYTICS.SRC.PARTY_PAGE_UA,
		unifiedLogging = signalState.unifiedLogging,
	})
end

local function TrailingTextItemView(props)
	local signalState = SignalsReact.useSignalState(props.itemSignal)
	local isSectionHeader = signalState.kind == ConversationListItemKind.SectionHeader
	local chatPagePadding = useChatPagePadding()
	return React.createElement(View, {
		tag = "size-full-0 auto-y padding-y-small",
		padding = {
			left = UDim.new(0, chatPagePadding.left),
			right = UDim.new(0, chatPagePadding.right),
		},
	}, {
		Text = React.createElement(Text, {
			tag = {
				["size-full-0 auto-y text-wrap text-align-x-left"] = true,
				["text-title-medium content-emphasis"] = isSectionHeader,
				["text-body-small content-default"] = not isSectionHeader,
			},
			Text = signalState.text,
		}),
	})
end

local function SuggestedUserItemView(props)
	local signalState = SignalsReact.useSignalState(props.itemSignal)
	local signalState2 = SignalsReact.useSignalState(signalState.presentationSignal)
	local renderSuggestedUser = signalState2.renderSuggestedUser
	local chatPagePadding = useChatPagePadding()
	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		padding = {
			left = UDim.new(0, chatPagePadding.left),
			right = UDim.new(0, chatPagePadding.right),
		},
	}, {
		[signalState.id] = if renderSuggestedUser ~= nil then renderSuggestedUser(signalState.suggestedUser) else nil,
	})
end

local recyclableView = ViewRecycler.createRecyclableView(StatefulConversationItemView, v)
local recyclableView2 = ViewRecycler.createRecyclableView(BindingConversationItemView)
local recyclableView3 = ViewRecycler.createRecyclableView(CanvasPaddingItemView)
local recyclableView4 = ViewRecycler.createRecyclableView(TrailingTextItemView, v)

local itemTypes = table.freeze({
	[ConversationListItemKind.CanvasBottomPadding] = recyclableView3,
	[ConversationListItemKind.CanvasTopPadding] = recyclableView3,
	[ConversationListItemKind.ChatLandingModal] = ViewRecycler.createRecyclableView(ChatLandingModalItemView),
	[ConversationListItemKind.Conversation] =
		if FFlagAppChatUseBindingViewRecyclerConversationRow then recyclableView2 else recyclableView,

	[ConversationListItemKind.GroupLink] = ViewRecycler.createRecyclableView(GroupLinkItemView, v),
	[ConversationListItemKind.QuickStartLink] = ViewRecycler.createRecyclableView(
		QuickStartItemView,
		v
	),
	[ConversationListItemKind.SectionHeader] = recyclableView4,
	[ConversationListItemKind.SocialCarousel] = ViewRecycler.createRecyclableView(
		SocialCarouselItemView,
		v
	),
	[ConversationListItemKind.StatusText] = recyclableView4,
	[ConversationListItemKind.SuggestedUser] = ViewRecycler.createRecyclableView(
		SuggestedUserItemView,
		v
	),
	[ConversationListItemKind.SuggestedUserPlaceholder] =
		if FFlagFriendsChatSuggestedUsers then ViewRecycler.createRecyclableView(SuggestedUserItemView, v) else nil,
})

local function getItemType(p)
	local itemType = itemTypes[p.kind]
	assert(itemType ~= nil, `ConversationListViewRecycler: unknown item kind "{tostring(p.kind)}"`)
	return itemType
end

local function getItemKey(p)
	return p.id
end

local function canvasBottomPadding(height, backgroundStyle)
	return {
		id = "CanvasBottomPadding",
		kind = ConversationListItemKind.CanvasBottomPadding,
		height = height,
		backgroundStyle = backgroundStyle,
	}
end

local function canvasTopPadding(height, backgroundStyle)
	return {
		id = "CanvasTopPadding",
		kind = ConversationListItemKind.CanvasTopPadding,
		height = height,
		backgroundStyle = backgroundStyle,
	}
end

local function chatLandingModal()
	return {
		id = "UnfilteredThreadsFtux",
		kind = ConversationListItemKind.ChatLandingModal,
	}
end

local function conversation(id, presentationSignal, hideDivider: boolean?)
	return {
		id = tostring(id),
		kind = ConversationListItemKind.Conversation,
		presentationSignal = presentationSignal,
		hideDivider = hideDivider,
	}
end

local function groupLink(entryHeight)
	return {
		id = "ConversationGroupsEntryContainer",
		kind = ConversationListItemKind.GroupLink,
		entryHeight = entryHeight,
	}
end

local function quickStart(entryHeight)
	return {
		id = "PartyQuickStartContainer",
		kind = ConversationListItemKind.QuickStartLink,
		entryHeight = entryHeight,
	}
end

local function socialCarousel(customTileList, isInExperience, unifiedLogging)
	return {
		id = "SocialCarousel",
		kind = ConversationListItemKind.SocialCarousel,
		customTileList = customTileList,
		isInExperience = isInExperience,
		unifiedLogging = unifiedLogging,
	}
end

local function suggestedUser(suggestedUser2, presentationSignal)
	return {
		id = suggestedUser2.id,
		kind = suggestedUser2.kind,
		suggestedUser = suggestedUser2,
		presentationSignal = presentationSignal,
	}
end

return table.freeze({
	canvasBottomPadding = canvasBottomPadding,
	canvasTopPadding = canvasTopPadding,
	chatLandingModal = chatLandingModal,
	conversation = conversation,
	getItemKey = getItemKey,
	getItemType = getItemType,
	groupLink = groupLink,
	quickStart = quickStart,
	socialCarousel = socialCarousel,
	suggestedUser = suggestedUser,
})