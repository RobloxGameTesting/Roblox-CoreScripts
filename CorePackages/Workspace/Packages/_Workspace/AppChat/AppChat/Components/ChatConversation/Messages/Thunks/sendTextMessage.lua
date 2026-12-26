local AppChat = script:FindFirstAncestor("AppChat")
local SendTextMessage = require(AppChat.Conversations.Thunks.SendTextMessage)
local result = require(AppChat.Logger):new(script.Name)

return function(...)
	result:info("Sending text message")
	return SendTextMessage(...)
end