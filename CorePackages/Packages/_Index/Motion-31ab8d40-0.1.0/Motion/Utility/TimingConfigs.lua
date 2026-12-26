-- 2 of 2 functions are the same as in Motion 0.0.7 (Roblox, MIT) and take their names from there

local Motion = script.Parent.Parent
local Types = require(Motion.Types)
local TransitionPreset = require(Motion.Enums.TransitionPreset)
local TimingConfigs = {}

TimingConfigs.presets = {
	[TransitionPreset.Default] = {
		duration = 0.3,
		easingStyle = { 0.2, 0, 0, 1 },
		delay = 0,
	},

	[TransitionPreset.Quick] = {
		duration = 0.05,
		easingStyle = { 0.2, 0, 0, 1 },
		delay = 0,
	},

	[TransitionPreset.Slow] = {
		duration = 1,
		easingStyle = { 0.2, 0, 0, 1 },
		delay = 0,
	},
}

function TimingConfigs.getDefaultTransition()
	local defaultConfig = TimingConfigs.presets[TransitionPreset.Default]

	return {
		duration = defaultConfig.duration,
		easingStyle = defaultConfig.easingStyle,
		delay = defaultConfig.delay,
	}
end

function TimingConfigs.createDefaultTransitionState()
	return {
		default = TimingConfigs.getDefaultTransition(),
	}
end

return TimingConfigs