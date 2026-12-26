local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local DateTime = require(parent.Time).DateTime
local GenerateStringId = require(parent.AppCommonLib).GenerateStringId

local MessageModel = require(script.Parent.MessageModel)

local MockMessageModel = {}

function MockMessageModel.mock(items)
	local messageModel = MessageModel.new()

	messageModel.id = GenerateStringId()
	messageModel.senderTargetId = GenerateStringId()
	messageModel.conversationId = GenerateStringId()
	messageModel.senderType = MessageModel.SenderTypes.User
	messageModel.content = "MESSAGE CONTENT"
	messageModel.messageType = MessageModel.MessageTypes.PlainText

	messageModel.read = false
	messageModel.sent = DateTime.now()
	messageModel.previousMessageId = nil
	messageModel.filteredForReceivers = false

	if items ~= nil then
		for k, item in pairs(items) do
			messageModel[k] = item
		end
	end

	return messageModel
end

setmetatable(MockMessageModel, { __index = MessageModel })

return MockMessageModel