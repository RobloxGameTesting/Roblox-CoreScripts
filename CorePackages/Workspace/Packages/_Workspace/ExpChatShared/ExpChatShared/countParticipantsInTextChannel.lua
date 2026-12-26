local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local parent = ExpChatShared.Parent
local List = require(parent.llama).List

local function getNumberOfParticipants(instance)
	return List.count(instance:GetChildren(), function(textSource)
		return textSource:IsA("TextSource")
	end)
end

return getNumberOfParticipants