local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local ExpChatGlobalTabDefaultExperimentation = require(parent.SocialExperiments).ExpChatGlobalTabDefaultExperimentation

local isGlobalMessagePrefixEnabled2

local function isGlobalMessagePrefixEnabled()
	if isGlobalMessagePrefixEnabled2 == nil then
		isGlobalMessagePrefixEnabled2 = ExpChatGlobalTabDefaultExperimentation.getIsGlobalMessagePrefixEnabled()
	end
	return isGlobalMessagePrefixEnabled2
end

return isGlobalMessagePrefixEnabled