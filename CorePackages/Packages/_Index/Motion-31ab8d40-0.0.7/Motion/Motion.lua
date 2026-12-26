-- 4 of 4 functions are the same as in Motion 0.0.7 (Roblox, MIT) and take their names from there

local Types = require(script.Parent.Types)

local TransitionPreset = require(script.Parent.Enums.TransitionPreset)

local TimingConfigs = require(script.Parent.Utility.TimingConfigs)
local defaultTimings = TimingConfigs.presets
local defaultTransition = defaultTimings[TransitionPreset.Default]

local Motion = {}

local function getTransition(state) -- 1 equivalent call inferred from this helper
	return state.transition or { default = defaultTransition }
end

function Motion.createState(values, transitions)
	local state = {
		transition = {
			default = transitions and transitions.default or defaultTransition,
		},
	}

	for propName, value in values do
		state[propName] = value
		if transitions and transitions[propName] then
			getTransition(state)[propName] = transitions[propName] -- inferred equivalent call
		end
	end

	return state
end

function Motion.transition(presetOrConfig, overrides)
	local config
	if type(presetOrConfig) == "string" then
		config = defaultTimings[presetOrConfig] or defaultTransition
	else
		config = presetOrConfig
	end

	local transition = {
		duration = config and config.duration or defaultTransition.duration,
		easingStyle = config and config.easingStyle or defaultTransition.easingStyle,
		delay = config and config.delay or defaultTransition.delay,
	}

	if overrides then
		if overrides.duration then
			transition.duration = overrides.duration
		end
		if overrides.easingStyle then
			transition.easingStyle = overrides.easingStyle
		end
		if overrides.delay then
			transition.delay = overrides.delay
		end
	end

	return transition
end

function Motion.animate(state, animators)
	if not state then
		return
	end

	local transition = state.transition or { default = defaultTransition }

	for propertyName, animator in animators do
		local propTransition = transition[propertyName]

		local timing = if propTransition ~= nil then propTransition else transition.default

		if timing.delay and timing.delay > 0 then
			local timingWithCallback = table.clone(timing)
			task.delay(timing.delay, function()
				animator(state[propertyName], timingWithCallback)
			end)
		else
			animator(state[propertyName], timing)
		end
	end
end

return Motion