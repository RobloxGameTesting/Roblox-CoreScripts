local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")
local dependencies = require(CrossExperienceVoice.dependencies)

local React = dependencies.React
local ReactOtter = dependencies.ReactOtter

local Types = require(CrossExperienceVoice.Common.Types)

return function(p: number)
	local ref = React.useRef(nil)
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(p, function()
		if ref.current then
			ref.current()
			ref.current = nil
		end
	end)

	local callback = React.useCallback(function(p, callback)
		local function animateStep(data, current) -- 1 equivalent call inferred from this helper
			ref.current = current
			fn(ReactOtter.ease(data.value, {
				duration = data.durationInMs / 1000,
				easingStyle = data.easingStyle,
			}))
		end

		local function animateImpl(list, index: number, callback)
			local data = list[index]
			if data ~= nil then
				animateStep(data, function() -- inferred equivalent call
					if callback then
						callback(index)
					end
					animateImpl(list, index + 1, callback)
				end)
			end
		end

		return animateImpl(p, 1, callback)
	end, {})

	return animatedBinding, callback
end