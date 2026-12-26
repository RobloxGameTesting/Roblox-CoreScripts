local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)

local ExpChatPresetChatAutocompleteExperimentation = require(parent.SocialExperiments).ExpChatPresetChatAutocompleteExperimentation

local FFlagExpChatPresetChatSendEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatSendEnabled

return game:DefineFastFlag("ExpChatPresetChatAutocompleteEnabled3", false)
	and ExpChatPresetChatAutocompleteExperimentation.isEnabled()
	and FFlagExpChatPresetChatSendEnabled