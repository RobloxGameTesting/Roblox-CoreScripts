local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local HttpService = game:GetService("HttpService")

local React = require(parent.React)
local memo = React.memo
local useMemo = React.useMemo
local useIsUserPending = require(AppChat.Hooks.useIsUserPending)
local useRelativeTimestampBinding = require(AppChat.Hooks.useRelativeTimestampBinding)
local useChatPagePadding = require(AppChat.Contexts.ChatPagePadding.useChatPagePadding)

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local useTextSizeOffset = UIBlox.Core.Style.useTextSizeOffset
local Cryo = require(parent.Cryo)

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local GetTextSize = require(parent.Style).GetTextSize

local getBoldTextTheme = require(script.Parent.Utils.getBoldTextTheme)

local ConversationCell = require(AppChat.Components.Cells).ConversationCell
local ConversationRelativeTimestamp = require(script.Parent.ConversationRelativeTimestamp)
local DomLocators = require(AppChat.Utils.DomLocators)
local SquadJoinButton = require(parent.Squads.SquadJoinButton)
local SquadButtonSourceEnum = require(parent.Squads.Enums).SquadButtonSourceEnum
local SquadComponentAccessWrapper = require(parent.Squads.SquadComponentAccessWrapper)

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useNavigation = require(parent.Navigation).useNavigation
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useActivationOnFocus = require(parent.FocusNavigationUtils).useActivationOnFocus

local getFFlagDebugAppChat = require(AppChat.Flags.getFFlagDebugAppChat)
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local FFlagAppChatTimestampInSubtitle = require(AppChat.Flags.FFlagAppChatTimestampInSubtitle)
local FFlagAppChatUseActivationOnFocus = require(parent.SharedFlags).FFlagAppChatUseActivationOnFocus
local conversationFocusActivationDelaySeconds = require(AppChat.Flags.conversationFocusActivationDelaySeconds)
local FFlagAppChatEnableU13ChatOptIn = require(parent.SharedFlags).FFlagAppChatEnableU13ChatOptIn

local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local ChatLandingTelemetryLayer = require(AppChat.Telemetry.Layers.ChatLandingTelemetryLayer)

local Constants = require(AppChat.Constants)

local RemovedConversation = require(AppChat.Conversations.Actions.RemovedConversation)

local EnumScreens = require(AppChat.EnumScreens)
local Conversation = require(AppChat.Models.Conversation)
local shouldShowOSAForConversation = require(AppChat.Utils.shouldShowOSAForConversation)
local shouldShowU13ChatOptInForConversation = require(AppChat.Utils.shouldShowU13ChatOptInForConversation)

local GetOverlayStore = require(AppChat.Stores.GetOverlayStore)
local OverlayTypes = require(AppChat.Stores.GetOverlayStore.OverlayTypes)
local useChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext).useChatPlacementContext

local useCanAccessParty = require(parent.Squads.useCanAccessParty)

local types = require(AppChat.types)

local v = {
	entryHeight = 64,
	boldTitle = true,
	onSquadJoinButtonActivated = function() end,
}

local function ConversationEntry(entry)
	local joined = Cryo.Dictionary.join(v, entry)
	local style = useStyle()
	local tokens = useTokens()
	local textSizeOffset = useTextSizeOffset()
	local telemetry = useTelemetry(ChatLandingTelemetryLayer.Context)
	local conversation = joined.conversation
	local hasGroupUp = conversation.hasGroupUp

	local isUserPending = useIsUserPending(conversation)
	local hasUnreadMessages = conversation.hasUnreadMessages and not isUserPending

	local boldTitle = hasUnreadMessages and not hasUnreadMessages
	local style2 = if boldTitle then getBoldTextTheme(style) else style

	local dispatch = useDispatch()
	local chatPlacementContext = useChatPlacementContext()
	local chatPagePadding = useChatPagePadding()

	local captionSubHeader = style2.Font.CaptionSubHeader
	local product = style2.Font.BaseSize * captionSubHeader.RelativeSize
	local shortRelativeTime = joined.conversation.shortRelativeTime or ""
	local timestampText = useRelativeTimestampBinding(joined.conversation.unixTime)

	local result = useMemo(function()
		return GetTextSize(shortRelativeTime, product, tokens.Typography.CaptionLarge.Font, Vector2.new(10000, 10000)).X
	end, {
		shortRelativeTime,
		captionSubHeader.Font,
		product,
		textSizeOffset,
		tokens.Typography.CaptionLarge.Font,
	})

	local subTitleTimestamp = if FFlagAppChatTimestampInSubtitle then timestampText else nil
	local ref = React.useRef(nil)
	local navigation = useNavigation()
	local v2 = false
	if navigation.getScreenProps then
		v2 = navigation.getScreenProps("wideMode", v2)
	end
	React.useEffect(function()
		joined.fireImpressionEvent(joined.conversation)
	end, {})

	local overlayStore = GetOverlayStore(false)

	local callback = React.useCallback(function(conversationId: string)
		navigation.navigate(EnumScreens.ChatConversation, {
			conversationId = conversationId,
			isNavigatedFromGroupOSAJoin = true,
		})
	end, { navigation })

	local callback2 = React.useCallback(
		function(conversationId: string, impressionId: string?, modalVariant: string?, p: string?, callback2)
			overlayStore.showOverlay(OverlayTypes.GroupOSADialog, {
				conversationId = conversationId,
				impressionId = impressionId,
				modalVariant = modalVariant,
				onJoin = function()
					overlayStore.dismissOverlay()
					if callback2 then
						callback2(conversationId)
					else
						callback(conversationId)
					end
				end,
				onDecline = function()
					if conversationId and p == Conversation.Type.MULTI_USER_CONVERSATION then
						dispatch(RemovedConversation(conversationId))
					end
					overlayStore.dismissOverlay()
				end,
			})
		end,
		{
			callback,
			dispatch,
		}
	)

	local callback3 = React.useCallback(
		function(p)
			local guid
			local card
			if shouldShowU13ChatOptInForConversation(p) then
				card = Constants.OptInVariant.ChatOptInInfoCard
			elseif shouldShowOSAForConversation(p) then
				card = Constants.OptInVariant.OsaContextCard
			end

			if card then
				guid = HttpService:GenerateGUID(false)
				callback2(p.id, guid, card, p.conversationType)
			elseif joined.onActivated then
				joined.onActivated(p)
			end

			joined.fireClickEvent(p, telemetry, guid)
		end,
		{
			callback2,
			joined.onActivated,
			joined.fireClickEvent,
			telemetry,
		}
	)

	local onSquadJoinButtonActivated = joined.onSquadJoinButtonActivated
	local onActivated = React.useCallback(
		function(p: string)
			local card
			if shouldShowOSAForConversation(conversation) then
				card = Constants.OptInVariant.OsaContextCard
			elseif
				FFlagAppChatEnableU13ChatOptIn
				and shouldShowU13ChatOptInForConversation(conversation)
				and conversation.conversationType == Conversation.Type.MULTI_USER_CONVERSATION
			then
				card = Constants.OptInVariant.ChatOptInInfoCard
			end

			if card and callback2 then
				local guid = HttpService:GenerateGUID(false)
				callback2(
					p,
					guid,
					card,
					conversation.conversationType,
					onSquadJoinButtonActivated
				)
			elseif onSquadJoinButtonActivated then
				onSquadJoinButtonActivated(p)
			end
		end,
		{
			callback2,
			conversation,
			onSquadJoinButtonActivated,
		}
	)

	local onActivated2 = callback3
	if FFlagAppChatUseActivationOnFocus then
		useActivationOnFocus(
			v2,
			ref,
			function()
				onActivated2(conversation)
			end,
			function(p)
				return if p then p.cell else nil
			end,
			function()
				return conversation and conversation.id
			end,
			nil,
			conversationFocusActivationDelaySeconds
		)
	else
		local focusNavigation = React.useContext(ReactFocusNavigation.FocusNavigationContext)
		React.useEffect(function()
			if v2 and onActivated2 and focusNavigation then
				local result = focusNavigation.focusedGuiObject:subscribe(function(cell)
					if ref.current and cell == ref.current.cell then
						onActivated2(conversation)
					end
				end)
				return function()
					result:unsubscribe()
				end
			end
			return function() end
		end, { onActivated2, v2, focusNavigation })
	end

	local children = joined.children or {}

	local size_1900 = tokens.Size.Size_1900

	local canAccessParty = useCanAccessParty()

	local v3 = if hasUnreadMessages then tokens.Size.Size_200 + tokens.Gap.XSmall else 0

	local right = chatPagePadding.right

	local childWidth
	if canAccessParty and hasGroupUp then
		childWidth = right + size_1900
	elseif FFlagAppChatTimestampInSubtitle then
		childWidth = if hasUnreadMessages then tokens.Gap.Medium + tokens.Size.Size_200 else 0
	else
		childWidth = result + v3 + right
	end

	local squadButton
	if canAccessParty and hasGroupUp and conversation.id then
		squadButton = React.createElement(SquadComponentAccessWrapper, {
			parentChannelId = conversation.id,
		}, {
			React.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(0, size_1900, 1, 0),
				LayoutOrder = 2,
			}, {}, {
				layout = React.createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				padding = React.createElement("UIPadding", { PaddingRight = UDim.new(0, 0) }),
				button = React.createElement(SquadJoinButton, {
					conversationId = conversation.id,
					isFullWidth = false,
					isInCard = false,
					layoutOrder = 0,
					onActivated = onActivated,
					Selectable = false,
					shouldAnimate = false,
					squadLocation = chatPlacementContext.chatPlacement,
					squadButtonSource = SquadButtonSourceEnum.ConversationEntry,
					testId = if FFlagDebugAppChatEnableDomLocators
						then DomLocators.chatLandingConversationEntrySquadButton(conversation.title)
						else nil,
				}),
			}),
		})
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, joined.entryHeight),
		BackgroundTransparency = 1,
		ref = ref,
	}, {
		cell = React.createElement(
			ConversationCell,
			{
				Size = UDim2.new(1, 0, 0, joined.entryHeight),
				conversation = joined.conversation,
				childWidth = childWidth,
				subTitleText =
					if getFFlagDebugAppChat() then joined.conversation.id else joined.conversation.lastMessageContent,
				subTitleTimestamp = subTitleTimestamp,
				onActivated = onActivated2,
				style = style2,
				boldTitle = boldTitle,
				hideLeftAvatarPadding = true,
				onSquadJoinButtonActivated = joined.onSquadJoinButtonActivated,
				paddingLeft = chatPagePadding.left,
				paddingRight = chatPagePadding.right,
				testId = if FFlagDebugAppChatEnableDomLocators
					then DomLocators.chatLandingConversationEntry(conversation.title)
					else nil,
			},
			Cryo.Dictionary.join(children, {
				timeStamp = if squadButton or FFlagAppChatTimestampInSubtitle
					then nil
					else React.createElement(ConversationRelativeTimestamp, {
						timestampText = timestampText,
						hasUnreadMessages = hasUnreadMessages,
					}),
				unreadDot = if FFlagAppChatTimestampInSubtitle and not squadButton and hasUnreadMessages
					then React.createElement(Foundation.View, { tag = "size-200-200 radius-circle bg-action-emphasis" })
					else nil,

				squadButton = squadButton,
			})
		),
	})
end

return memo(ConversationEntry)