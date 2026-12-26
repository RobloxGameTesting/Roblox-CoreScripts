local AppChat = script:FindFirstAncestor("AppChat")

local ReceivedMessages = require(AppChat.Conversations.Actions.ReceivedMessages)
local MessageModel = require(AppChat.Models.MessageModel)
local reportAnalyticsForNewMessages = require(AppChat.Utils.reportAnalyticsForNewMessages)
local result = require(AppChat.Logger):new(script.Name)

return function(key, p, p2)
	return function(object)
		local messageModel = MessageModel.fromSentChannelsApi(p, key, p2)

		if not messageModel then
			return
		end

		reportAnalyticsForNewMessages(messageModel, key)

		local conversation = object:getState().ChatAppReducer.Conversations[key]
		if not conversation then
			result:warning(
				"Dropping ReceivedChatResponse because conversation {} is no longer in state",
				key
			)
			return
		end
		if conversation.messages:Length() > 0 then
			messageModel.previousMessageId = conversation.messages:Last().id
		end
		object:dispatch(ReceivedMessages(key, { messageModel }))
	end
end