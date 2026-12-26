local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Otter = require(parent.Otter)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local useAnimatedBinding = ReactOtter.useAnimatedBinding

local usePreferences = require(Foundation.Providers.Preferences.usePreferences)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function useOverlayTransition(p)
	local tokens = useTokens()
	local reducedMotion = usePreferences().reducedMotion
	local isOpen = p.isOpen
	local onExited = p.onExited

	local state, setState = React.useState(isOpen)

	local isAnimating, setIsAnimating = React.useState(isOpen)
	local v = if isOpen then 1 else 0

	local progress, fn = useAnimatedBinding(0, function(p: number)
		setIsAnimating(false)
		if p == 0 and not isOpen and state then
			setState(false)
			if onExited then
				onExited()
			end
		end
	end)

	React.useEffect(function()
		if isOpen then
			setState(true)
		end

		if reducedMotion then
			fn((Otter.instant(v)))
		else
			setIsAnimating(progress:getValue() ~= v)
			fn(Otter.ease(v, {
				easingStyle = if isOpen then tokens.Ease.StandardOut else tokens.Ease.StandardIn,
				duration = if isOpen then tokens.Time.Time_300 else tokens.Time.Time_200,
			}))
		end
	end, { isOpen, v, reducedMotion, tokens, progress, fn })

	return {
		isMounted = isOpen or state,
		isAnimating = isAnimating,
		progress = progress,
	}
end

return useOverlayTransition