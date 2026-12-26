local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local usePreferences = require(Foundation.Providers.Preferences.usePreferences)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function useEasedProgress(current: number)
	local tokens = useTokens()
	local preferences = usePreferences()

	local state, setState = React.useState(false)

	local callback = React.useCallback(function()
		setState(false)
	end, {})

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(current, callback)

	local ref = React.useRef(current)
	if ref.current ~= current then
		ref.current = current
		if not preferences.reducedMotion then
			setState(true)
		end
	end

	React.useEffect(function()
		if preferences.reducedMotion then
			fn((ReactOtter.instant(current)))
			setState(false)
		else
			fn(ReactOtter.ease(current, {
				duration = tokens.Time.Time_200,
				easingStyle = tokens.Ease.StandardOut,
			}))
		end
	end, { current, preferences.reducedMotion, tokens.Ease.StandardOut, tokens.Time.Time_200 })

	return animatedBinding, state
end

return useEasedProgress