local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local ExpChatPresetChatEmojiTabExperimentation = require(parent.SocialExperiments).ExpChatPresetChatEmojiTabExperimentation

local ExpChatPresetChatEmojiEffectExperimentation = require(parent.SocialExperiments).ExpChatPresetChatEmojiEffectExperimentation

local FFlagExpChatMessageEffectChatWindowEnlargeRolloutEnabled = require(ExpChat.Flags.FFlagExpChatMessageEffectChatWindowEnlargeRolloutEnabled)

local v

local function isChatWindowEnlargeEnabled()
	if v == nil then
		v = FFlagExpChatMessageEffectChatWindowEnlargeRolloutEnabled
			or ExpChatPresetChatEmojiTabExperimentation.getIsEmphasizedRenderingEnabled()
			or ExpChatPresetChatEmojiEffectExperimentation.getHasChatWindowEnlargeEffect()
	end
	return v
end

return isChatWindowEnlargeEnabled