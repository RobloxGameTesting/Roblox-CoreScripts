local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local useTokens = Foundation.Hooks.useTokens

local options = {
	duration = 0.2,
	easingStyle = Enum.EasingStyle.Sine,
}

local function FadeCover(props)
	local tokens = useTokens()
	local onFaded = props.onFaded
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0, function(x: number)
		if x >= 1 then
			onFaded()
		end
	end)

	React.useEffect(function()
		fn((ReactOtter.ease(1, options)))
	end, {})

	local surface_0 = tokens.Color.Surface.Surface_0
	return React.createElement(Foundation.View, {
		tag = "size-full",
		backgroundStyle = animatedBinding:map(function(value: number)
			return {
				Color3 = surface_0.Color3,
				Transparency = math.lerp(surface_0.Transparency, 1, value),
			}
		end),
		testId = "--moments-feed-switch-fade",
	})
end

local function FeedSwitchFade(props)
	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(0)
	local state3, setState3 = React.useState(props.feedKey)

	if state3 ~= props.feedKey then
		setState3(props.feedKey)
		setState(state + 1)
	end

	local onFaded = React.useCallback(function()
		setState2(state)
	end, { state })

	if state2 == state then
		return nil
	end

	local children = {
		[`Cover{state}`] = React.createElement(FadeCover, { onFaded = onFaded }),
	}
	return React.createElement(Foundation.View, {
		tag = "size-full",
		backgroundStyle = { Transparency = 1 },
		ZIndex = props.ZIndex,
	}, children)
end

return FeedSwitchFade