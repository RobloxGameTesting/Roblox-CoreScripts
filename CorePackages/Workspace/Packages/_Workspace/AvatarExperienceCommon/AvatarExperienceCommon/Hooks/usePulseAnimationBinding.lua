local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local parent = AvatarExperienceCommon.Parent
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local Otter = require(parent.Otter)
local useAnimatedBinding = ReactOtter.useAnimatedBinding

local _ = {
	easeIn = 1,
	easeOut = 10,
}

local _ = {
	easeOut = 1,
	easeIn = 0,
}

local options = {
	frequency = 10,
	dampingRatio = 1,
}

local function usePulseAnimationBinding(flag: boolean?)
	local ref = React.useRef(nil)

	local callback = React.useCallback(function(p)
		if ref.current and flag then
			if p.thickness == 10 then
				ref.current({
					thickness = Otter.instant(1),
					transparency = Otter.instant(0),
				})
			elseif p.thickness == 1 then
				ref.current({
					thickness = Otter.ease(10, options),
					transparency = Otter.ease(1, options),
				})
			end
		end
	end, { flag })

	local animatedBinding, current = useAnimatedBinding({ thickness = 0, transparency = 0 }, callback)

	React.useEffect(function()
		if flag then
			if not ref.current then
				ref.current = current
			end
			current({
				thickness = Otter.ease(10, options),
				transparency = Otter.ease(1, options),
			})
		end

		return function()
			current({
				thickness = Otter.instant(0),
				transparency = Otter.instant(0),
			})
		end
	end, { flag })

	return animatedBinding
end

return usePulseAnimationBinding