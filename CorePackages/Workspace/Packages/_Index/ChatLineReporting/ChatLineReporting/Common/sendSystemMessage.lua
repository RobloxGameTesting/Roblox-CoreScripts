local ChatLineReporting = script:FindFirstAncestor("ChatLineReporting")
local TextChatService = game:GetService("TextChatService")

local Constants = require(ChatLineReporting.Common.Constants)

local function findTextChannel(childName: string)
	local child = TextChatService:FindFirstChild(childName, true)
	while not child do
		wait()
		child = TextChatService:FindFirstChild(childName, true)
	end
	return child
end

function sendSystemMessage(message: string)
	if message then
		local textChannel = findTextChannel(Constants.ChannelTypes.System)
		textChannel:DisplaySystemMessage(message)
	end
end

return sendSystemMessage