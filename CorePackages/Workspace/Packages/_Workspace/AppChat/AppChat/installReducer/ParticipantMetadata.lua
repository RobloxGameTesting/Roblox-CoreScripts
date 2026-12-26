local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local Rodux = require(parent.Rodux)

local RemovedConversation = require(AppChat.Conversations.Actions.RemovedConversation)

local AppChatNetworking = require(parent.AppChatNetworking)
local v = {}

return Rodux.createReducer(v, {
	[AppChatNetworking.rodux.GetConversationsParticipantsMetadata.Succeeded.name] = function(p, p2)
		local responseBody = p2.responseBody

		for k, value in responseBody.conversation_participants_metadata do
			local dict = {}
			for k2, value2 in value.participants_metadata do
				local v = { isPending = value2.is_pending }
				v.isBlocked = value2.is_blocked
				v.isInviter = value2.is_inviter
				v.isInvited = value2.is_invited
				dict[k2] = v
			end

			p = Cryo.Dictionary.join(p, { [k] = dict })
		end

		return p
	end,
	[RemovedConversation.name] = function(p, p2)
		local conversationId = p2.conversationId
		if not conversationId then
			return p
		end
		return Cryo.Dictionary.join(p, { [conversationId] = Cryo.None })
	end,
})