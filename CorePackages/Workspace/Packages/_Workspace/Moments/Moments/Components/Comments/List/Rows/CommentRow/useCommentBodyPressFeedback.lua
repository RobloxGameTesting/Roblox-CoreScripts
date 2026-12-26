local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local FFlagMomentsCommentRowRedesign = require(Moments.Flags.FFlagMomentsCommentRowRedesign)
local getColorStyleWithTransparency = require(Moments.Utils.getColorStyleWithTransparency)

local ControlState = Foundation.Enums.ControlState
local useTokens = Foundation.Hooks.useTokens

local v = {
	duration = 0.08,
	easingStyle = Enum.EasingStyle.Quad,
}
local v2 = {
	duration = 0.15,
	easingStyle = Enum.EasingStyle.Quad,
}

local function isFadingState(current): boolean -- 2 equivalent calls inferred from this helper
	return current == ControlState.Hover or current == ControlState.Pressed
end

local function useCommentBodyPressFeedback(p: string, current: boolean)
	local tokens = useTokens()
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0)
	local ref = React.useRef(ControlState.Default)
	local ref2 = React.useRef(current)

	React.useLayoutEffect(function()
		ref2.current = current

		local fadingState = current and isFadingState(ref.current) -- inferred equivalent call
		fn((ReactOtter.instant(if fadingState then 1 else 0)))
	end, { p, current })

	local onStateChanged = React.useCallback(function(current)
		ref.current = current
		if ref2.current then
			local fadingState = isFadingState(current) -- inferred equivalent call
			fn(ReactOtter.ease(if fadingState then 1 else 0, if fadingState then v else v2))
		end
	end, { fn })

	local v3 = if FFlagMomentsCommentRowRedesign then tokens.Color.Content.Default else tokens.Color.Content.Emphasis
	local textStyle = React.useMemo(function()
		return animatedBinding:map(function(value: number)
			return getColorStyleWithTransparency(v3, value * 0.4)
		end)
	end, { animatedBinding, v3 })

	return {
		onStateChanged = onStateChanged,
		textStyle = textStyle,
	}
end

return useCommentBodyPressFeedback