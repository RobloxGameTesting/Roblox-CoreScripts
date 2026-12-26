local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local usePreferences = Foundation.Hooks.usePreferences

local options = {
	dampingRatio = 1,
	frequency = 3,
}

local function usePostStatusCardMotion(p: string?)
	local reducedMotion = usePreferences().reducedMotion
	local ref = React.useRef(nil)

	local function finishHiding() -- 2 equivalent calls inferred from this helper
		local current = ref.current
		ref.current = nil
		if current ~= nil then
			current()
		end
	end

	local callback = React.useCallback(function(x: number)
		if x <= 0 then
			finishHiding() -- inferred equivalent call
		end
	end, {})

	local shown, fn = ReactOtter.useAnimatedBinding(0, callback)

	React.useEffect(function()
		finishHiding() -- inferred equivalent call

		if p == nil then
			fn(ReactOtter.instant(0))
		elseif reducedMotion then
			fn(ReactOtter.instant(1))
		else
			fn(ReactOtter.spring(1, options))
		end
	end, { p, reducedMotion })

	React.useEffect(function()
		return finishHiding
	end, {})

	local hide = React.useCallback(function(current)
		if reducedMotion then
			current()
			return
		end
		ref.current = current
		fn(ReactOtter.spring(0, options))
	end, { reducedMotion, fn })

	return {
		shown = shown,
		hide = hide,
	}
end

return usePostStatusCardMotion