local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local ExpChatShared = require(parent.ExpChatShared)

local ExpChatGlobalTabDefaultExperimentation = require(parent.SocialExperiments).ExpChatGlobalTabDefaultExperimentation

local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs

local isGlobalTabDefault

local function isGlobalTabFirst()
	if isGlobalTabDefault == nil then
		isGlobalTabDefault = GetFFlagTextChatEnableUniverseChatTabs()
			and ExpChatGlobalTabDefaultExperimentation.getIsGlobalTabDefault()
	end
	return isGlobalTabDefault
end

return isGlobalTabFirst