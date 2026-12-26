local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local InteractionFeedback = require(parent.InteractionFeedback)

return {
	HapticFeedbackContext = { Default = "Default" },

	HapticFeedbackType = {
		Press = "Press",
		Hover = "Hover",
		Release = "Release",
	},

	HapticFeedbackConfig = {
		Default = {
			Press = { Haptic = Enum.HapticEffectType.UIClick },
			Hover = { Haptic = Enum.HapticEffectType.UIHover },
			Release = { Haptic = Enum.HapticEffectType.UIClick },
		},
	},
}