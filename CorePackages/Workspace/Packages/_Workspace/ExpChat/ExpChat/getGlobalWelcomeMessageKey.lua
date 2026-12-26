local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local ExpChatGlobalTabDefaultExperimentation = require(parent.SocialExperiments).ExpChatGlobalTabDefaultExperimentation

local globalWelcomeMessageKey

local function getGlobalWelcomeMessageKey()
	if globalWelcomeMessageKey == nil then
		globalWelcomeMessageKey = ExpChatGlobalTabDefaultExperimentation.getGlobalWelcomeMessageKey()
	end
	return globalWelcomeMessageKey
end

return getGlobalWelcomeMessageKey