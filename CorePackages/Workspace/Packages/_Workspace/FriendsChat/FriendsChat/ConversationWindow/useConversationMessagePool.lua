local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local GetConversationMessageListStore = require(parent.AppChat.GetConversationMessageListStore)
local GetConversationStore = require(parent.AppChat.GetConversationStore)

local ChatUIPrimitives = require(parent.ChatUIPrimitives)
local useMessagePool = ChatUIPrimitives.useMessagePool
local useMessageDisplayStore = require(script.Parent.Parent.Message.MessageDisplayStore.useMessageDisplayStore)
local FriendsChatTextMessage = require(script.Parent.Parent.Message.FriendsChatTextMessage)
local FriendsChatOsaSystemMessage = require(script.Parent.FriendsChatOsaSystemMessage)
local getOsaParticipantUserId = require(script.Parent.getOsaParticipantUserId)
local useLocalize = require(script.Parent.Parent.Utils.useLocalize)

local layout = React.createElement("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder })

local function useConversationMessagePool(data)
	local conversationId = data.conversationId
	local shouldReadMessages = data.shouldReadMessages

	local result = React.useMemo(function()
		if not shouldReadMessages then
			return function()
				return {}
			end
		end
		return function(p)
			return GetConversationMessageListStore(p).getOrderedIds(conversationId, p)
		end
	end, { conversationId, shouldReadMessages })

	local localize = useLocalize()

	local messageDisplayStore = useMessageDisplayStore(result, conversationId)

	local createSlotElement = React.useCallback(
		function(p)
			return React.createElement(FriendsChatTextMessage, {
				getDisplayId = p.getMessageId,
				getDisplayFromId = messageDisplayStore.getDisplayFromId,
				getMessageIdFromDisplayId = messageDisplayStore.getMessageIdFromDisplayId,
				getLayoutOrder = p.getLayoutOrder,
				chatWindowSettings = data.chatWindowSettings,
				textTransparency = data.textTransparency,
				isSpatialUIEnabled = data.isSpatialUIEnabled,
				localize = localize,
			})
		end,
		{
			messageDisplayStore,
			data.chatWindowSettings,
			data.textTransparency,
			data.isSpatialUIEnabled,
			localize,
		}
	)

	local messagePool = useMessagePool({
		messageIdsSignal = messageDisplayStore.getDisplayIds,
		createSlotElement = createSlotElement,
		maxSlots = 50,
	})

	local computed = React.useMemo(
		function()
			return Signals.createComputed(function(p)
				local clone = table.clone(messagePool(p))
				clone["$layout"] = layout
				local conversation = GetConversationStore(p).getConversation(conversationId, p)
				local osaParticipantUserId = getOsaParticipantUserId(conversation)
				if osaParticipantUserId then
					clone[`osa-system-message-{conversationId}`] = React.createElement(FriendsChatOsaSystemMessage, {
						conversationId = conversationId,
						userId = osaParticipantUserId,
						chatWindowSettings = data.chatWindowSettings,
						textTransparency = data.textTransparency,
						isSpatialUIEnabled = data.isSpatialUIEnabled,
						localize = localize,
					})
				end
				return clone
			end)
		end,
		{
			messagePool,
			conversationId,
			data.chatWindowSettings,
			data.textTransparency,
			data.isSpatialUIEnabled,
			localize,
		}
	)

	return computed
end

return useConversationMessagePool