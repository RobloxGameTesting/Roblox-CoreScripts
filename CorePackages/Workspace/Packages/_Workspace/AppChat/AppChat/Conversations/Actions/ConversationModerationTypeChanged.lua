local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Rodux = require(parent.Rodux)
local AppChatNetworking = require(parent.AppChatNetworking)

return Rodux.makeActionCreator(script.Name, function(conversationId: string, moderationType)
	return {
		conversationId = conversationId,
		moderationType = moderationType,
	}
end)