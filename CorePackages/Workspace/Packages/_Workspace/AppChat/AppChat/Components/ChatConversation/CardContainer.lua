local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SocialCards = require(parent.SocialCards)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useChatPagePadding = require(AppChat.Contexts.ChatPagePadding.useChatPagePadding)
local useChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext).useChatPlacementContext
local getOtherParticipants = require(AppChat.Conversations.getOtherParticipants)
local useGetConversationFromId = require(AppChat.Hooks.useGetConversationFromId)

local FFlagFriendsCallingClientGate_DEV = require(parent.SharedFlags).FFlagFriendsCallingClientGate_DEV

local Cards = SocialCards.Cards

local UserTile = require(parent.UserTile).UserTile
local LayoutMode = require(parent.UserTile).LayoutMode
local userPresence = require(parent.Foundation).Enums.UserPresence

local useTokens = Foundation.Hooks.useTokens

local function CardContainer(props)
	local localUserId = useLocalUserId()
	local flag = tostring(localUserId) == props.senderTargetId
	local tokens = useTokens()
	local chatPagePadding = useChatPagePadding()
	local chatPlacementContext = useChatPlacementContext()
	local otherParticipants
	if FFlagFriendsCallingClientGate_DEV then
		local getConversationFromId = useGetConversationFromId(props.conversationId)

		otherParticipants = React.useMemo(function()
			return getOtherParticipants(getConversationFromId, localUserId)
		end, { getConversationFromId, localUserId })
	end

	local vector2 = React.useMemo(function()
		return Vector2.new(tokens.Size.Size_700, tokens.Size.Size_700)
	end, { tokens })

	local size_200 = tokens.Size.Size_200

	local horizontalAlignment
	if not props.senderTargetId then
		horizontalAlignment = Enum.HorizontalAlignment.Center
	elseif flag then
		horizontalAlignment = Enum.HorizontalAlignment.Right
	else
		horizontalAlignment = Enum.HorizontalAlignment.Left
	end

	return React.createElement(Foundation.View, {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromScale(1, 0),
		testId = props.testId,
		layout = {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = horizontalAlignment,
			Padding = UDim.new(0, size_200),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
		},
		padding = {
			left = UDim.new(0, chatPagePadding.left),
			right = UDim.new(0, chatPagePadding.right),
			top = UDim.new(0, tokens.Padding.XSmall),
		},
	}, {
		Avatar = if props.senderTargetId and props.senderTargetId ~= localUserId
			then React.createElement(Foundation.View, {
				Size = UDim2.new(0, vector2.X, 0, vector2.Y),
				LayoutOrder = if flag then 2 else 1,
			}, {
				React.createElement(UserTile, {
					userId = props.senderTargetId,
					layoutMode = LayoutMode.compact,
					userPresenceType = userPresence.None,
				}),
			})
			else nil,

		Cards = if props.cards
			then React.createElement(
				Foundation.View,
				{
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = UDim2.new(1, if props.senderTargetId then -(vector2.X + size_200) else 0, 0, 0),
					LayoutOrder = if flag then 1 else 2,
				},
				React.createElement(Cards, {
					analyticsInfo = { moduleLocation = chatPlacementContext.chatPlacement },
					anchorPoint = if flag then Vector2.new(1, 0) else Vector2.new(0, 0),
					position = if flag then UDim2.fromScale(1, 0) else UDim2.fromScale(0, 0),
					cards = props.cards,
					conversationId = props.conversationId,
					otherParticipantIds = otherParticipants,
				})
			)
			else nil,
	})
end

return CardContainer