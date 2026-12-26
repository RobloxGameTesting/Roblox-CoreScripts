local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local AppChatNetworking = require(parent.AppChatNetworking)
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(conversationId: string, messages, newerBoundaryId: string?)
	local messages2 = {}
	local idSet = {}
	for _, message in messages do
		if message.id and not idSet[message.id] then
			idSet[message.id] = true
			table.insert(messages2, message)
		end
	end
	return { conversationId = conversationId, messages = messages2, newerBoundaryId = newerBoundaryId }
end)