local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")

local useSequentialAnimation = require(CrossExperienceVoice.Hooks.useSequentialAnimation)

return function(p: number, durationInMs: number, easingStyle)
	local sequentialAnimation, fn = useSequentialAnimation(p)

	local function animate(value: number)
		fn({
			{
				value = value,
				durationInMs = durationInMs,
				easingStyle = easingStyle,
			},
		}, nil)
	end

	return sequentialAnimation, animate
end