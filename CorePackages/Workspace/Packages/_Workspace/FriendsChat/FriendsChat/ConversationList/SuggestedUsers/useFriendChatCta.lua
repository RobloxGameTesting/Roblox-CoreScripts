local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local UserList = require(parent.UserList)
local ConversationChannels = require(parent.AppChat.ConversationChannels)
local GetConversationStore = require(parent.AppChat.GetConversationStore)

local ButtonVariant = Foundation.Enums.ButtonVariant
local ButtonTypes = UserList.Enums.ButtonTypes

local computed = Signals.createComputed(function()
	return nil
end)

local function NOOP() end

local function findOneToOneConversationId(conversations, participant: string)
	for _, conversation in conversations do
		local isOneToOne = conversation.type == ConversationChannels.Type.OneToOne
			or conversation.source == ConversationChannels.Source.Friends
		if isOneToOne and conversation.participants and table.find(conversation.participants, participant) then
			return conversation.id
		end
	end
	return nil
end

local function useOneToOneConversationId(participant: string, flag: boolean)
	local computed2 = React.useMemo(function()
		if not flag then
			return computed
		end
		local conversationStore = GetConversationStore(false)
		return Signals.createComputed(function(p)
			return findOneToOneConversationId(conversationStore.getConversations(p), participant)
		end)
	end, { participant, flag })
	return SignalsReact.useSignalState(computed2)
end

local function useFriendChatCta(participant: string, flag: boolean, callback)
	local oneToOneConversationId = useOneToOneConversationId(participant, flag)
	local onActivated = React.useMemo(function()
		if oneToOneConversationId == nil or callback == nil then
			return nil
		end
		return function()
			callback(oneToOneConversationId)
		end
	end, { oneToOneConversationId, callback })
	local result = React.useMemo(function()
		return {
			type = ButtonTypes.Chat,
			variant = ButtonVariant.Standard,
			onActivated = onActivated or NOOP,
			isDisabled = if onActivated == nil then true else nil,
			minWidth = UserList.DefaultPrimaryCtaMinWidth,
			maxWidth = UserList.DefaultPrimaryCtaMaxWidth,
		}
	end, { onActivated })
	return result, onActivated
end

return useFriendChatCta