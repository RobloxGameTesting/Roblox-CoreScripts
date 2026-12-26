local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local ConversationChannels = require(parent.AppChat.ConversationChannels)
local ExpChatConversationListAdapter = require(script.Parent.Parent.ConversationList.ExpChatConversationListAdapter)

local function toConversationModerationType(moderationType: string?): string? -- 1 equivalent call inferred from this helper
	if
		moderationType == ConversationChannels.ModerationType.TrustedComms
		or moderationType == ConversationChannels.ModerationType.Moderated
		or moderationType == ConversationChannels.ModerationType.Invalid
		or moderationType == ConversationChannels.ModerationType.UnknownType
	then
		return moderationType
	end
	return nil
end

local function useConversationModerationType(p)
	local conversationId = p.conversationId
	local hasConversationId = p.hasConversationId

	local conversationStore = ExpChatConversationListAdapter.getConversationStore()
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if not hasConversationId then
				return nil
			end
			local conversation = conversationStore.getConversation(conversationId, p)
			if conversation == nil then
				return nil
			end
			return toConversationModerationType(conversation.moderationType) -- inferred equivalent call
		end)
	end, { conversationStore, conversationId, hasConversationId })

	return (SignalsReact.useSignalState(computed))
end

return useConversationModerationType