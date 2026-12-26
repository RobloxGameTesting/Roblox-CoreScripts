local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local AppChatNetworking = require(parent.AppChatNetworking)

local ConversationChannels = require(AppChat.Models.ConversationChannels)

local parseNewConversationResponse = require(script.Parent.Parent.parseNewConversationResponse)

return function(p, p2, p3, p4: string?)
	return function(object)
		return object:dispatch(AppChatNetworking.rodux.CreateConversation.API(p, p2))
			:andThen(function(p)
				return parseNewConversationResponse(
					p.responseBody.conversations and p.responseBody.conversations[1],
					p3,
					p4
				)
			end)
	end
end