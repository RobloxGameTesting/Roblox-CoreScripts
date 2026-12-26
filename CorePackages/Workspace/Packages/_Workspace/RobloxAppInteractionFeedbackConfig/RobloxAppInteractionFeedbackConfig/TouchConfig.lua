local RobloxAppInteractionFeedbackConfig = script:FindFirstAncestor("RobloxAppInteractionFeedbackConfig")
local parent = RobloxAppInteractionFeedbackConfig.Parent
local InteractionFeedback = require(parent.InteractionFeedback)
local Sounds = require(parent.SoundManager).Sounds

return {
	Default = {
		SecondaryActivated = { Haptic = Enum.HapticEffectType.UIHover },
	},
	PlayExperienceButton = {
		Release = { Sound = Sounds.NotificationHigh.Name },
	},
	MakePurchase = {
		Press = {
			Sound = Sounds.Purchase.Name,
			Haptic = Enum.HapticEffectType.UIClick,
		},
	},
	TileLongPress = {
		Press = { Haptic = Enum.HapticEffectType.UIClick },
	},
}