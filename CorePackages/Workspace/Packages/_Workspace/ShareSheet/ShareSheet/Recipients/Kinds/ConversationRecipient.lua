local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local React = require(parent.React)

local ConversationUtils = require(ShareSheet.Utils.ConversationUtils)
local GetConversationListStore = require(parent.AppChat.GetConversationListStore)
local RecipientKind = require(script.Parent.RecipientKind)
local useExternalChatConversationEligibility = require(parent.AppChat.useExternalChatConversationEligibility)

local function create(conversation)
	return { kind = "conversation", id = conversation.id, conversation = conversation }
end

local function useEligibility(data)
	local conversations = React.useMemo(function()
		local conversations = table.create(#data.recipients)
		for k, recipient in data.recipients do
			conversations[k] = recipient.conversation
		end
		return conversations
	end, { data.recipients })

	local externalChatConversationEligibility = useExternalChatConversationEligibility({
		conversations = conversations,
		isActive = data.isActive,
		isGroupChatEnabled = data.isGroupChatEnabled,
		maxConversationCount = data.maxCount,
	})

	return React.useMemo(function()
		local eligibleConversationSet = {}
		for _, eligibleConversation in externalChatConversationEligibility.eligibleConversations do
			eligibleConversationSet[eligibleConversation] = true
		end
		return {
			isLoading = externalChatConversationEligibility.isLoading,
			isEligible = function(p): boolean
				return eligibleConversationSet[p.conversation] == true
			end,
		}
	end, { externalChatConversationEligibility })
end

return {
	create = create,
	kind = {
		useEligibility = useEligibility,
		canSend = function(p, p2)
			return p.canSendToConversation(p2.conversation)
		end,
		send = function(p, p2, p3)
			return p.sendToConversation(p2.conversation, p3)
		end,
		getName = function(p)
			return ConversationUtils.getDisplayName(p.conversation)
		end,
		getParticipantIds = function(p, p2)
			local participants = p.conversation.participants or {}
			local participants2 = {}
			for _, participant in participants do
				if participant ~= p2 then
					table.insert(participants2, participant)
				end
			end
			return participants2
		end,
	},
}