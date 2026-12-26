local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local ExpChatGlobalTabDefaultExperimentation = require(parent.SocialExperiments).ExpChatGlobalTabDefaultExperimentation

local isGlobalBubbleChatEnabled2

local function isGlobalBubbleChatEnabled()
	if isGlobalBubbleChatEnabled2 == nil then
		isGlobalBubbleChatEnabled2 = ExpChatGlobalTabDefaultExperimentation.getIsGlobalBubbleChatEnabled()
	end
	return isGlobalBubbleChatEnabled2
end

return isGlobalBubbleChatEnabled