local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local ExpChatPresetChatEmojiTabExperimentation = require(parent.SocialExperiments).ExpChatPresetChatEmojiTabExperimentation

local ExpChatPresetChatEmojiEffectExperimentation = require(parent.SocialExperiments).ExpChatPresetChatEmojiEffectExperimentation

local FFlagExpChatMessageEffectBorderlessBubbleChatRolloutEnabled = require(ExpChat.Flags.FFlagExpChatMessageEffectBorderlessBubbleChatRolloutEnabled)

local v

local function isBorderlessBubbleChatEnabled()
	if v == nil then
		v = FFlagExpChatMessageEffectBorderlessBubbleChatRolloutEnabled
			or ExpChatPresetChatEmojiTabExperimentation.getIsEmphasizedRenderingEnabled()
			or ExpChatPresetChatEmojiEffectExperimentation.getHasBorderlessBubbleChatEffect()
	end
	return v
end

return isBorderlessBubbleChatEnabled