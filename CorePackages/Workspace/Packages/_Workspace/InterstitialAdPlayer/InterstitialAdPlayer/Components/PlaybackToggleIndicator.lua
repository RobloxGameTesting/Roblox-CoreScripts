local InterstitialAdPlayer = script:FindFirstAncestor("InterstitialAdPlayer")
local parent = InterstitialAdPlayer.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local FFlagLuaAppInterstitialAdPlayerR5 = require(InterstitialAdPlayer.Flags.FFlagLuaAppInterstitialAdPlayerR5)

local Icon = Foundation.Icon
local View = Foundation.View
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens
local usePreferences = Foundation.Hooks.usePreferences
local v = if FFlagLuaAppInterstitialAdPlayerR5 then 48 else 64
local transparency = if FFlagLuaAppInterstitialAdPlayerR5 then 0.25 else nil
local options = { frequency = 4, dampingRatio = 1 }
local options2 = { duration = 0.15, easingStyle = Enum.EasingStyle.Quad }

local function PlaybackToggleIndicator(props)
	local tokens = useTokens()
	local reducedMotion = usePreferences().reducedMotion
	local state, setState = React.useState(false)
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0)

	local ref = if FFlagLuaAppInterstitialAdPlayerR5 then React.useRef(props.startPauseButtonShows) else nil

	if ref then
		ref.current = props.startPauseButtonShows
	end

	React.useEffect(function()
		if props.toggleCount == 0 then
			return
		end
		if ref and ref.current then
			setState(false)
			return
		end
		setState(true)

		local v = if reducedMotion then ReactOtter.instant(1) else ReactOtter.spring(1, options)
		fn(v)
		local thread = task.delay(0.8, function()
			local v = if reducedMotion then ReactOtter.instant(0) else ReactOtter.ease(0, options2)
			fn(v)
		end)
		local thread2 = task.delay(0.9500000000000001, function()
			setState(false)
		end)
		return function()
			task.cancel(thread)
			task.cancel(thread2)
		end
	end, { props.toggleCount, reducedMotion })

	if not state then
		return nil
	end

	return React.createElement(View, {
		testId = FFlagLuaAppInterstitialAdPlayerR5 and "interstitial-ad-player--playback-toggle" or nil,
		tag = "position-center-center anchor-center-center",
		Size = UDim2.fromOffset(v, v),
		scale = animatedBinding:map(function(value: number)
			return value * 0.25 + 0.75
		end),
		ZIndex = 3,
	}, {
		Circle = React.createElement(View, {
			tag = FFlagLuaAppInterstitialAdPlayerR5 and "row align-x-center align-y-center size-full radius-circle clip"
				or "row align-x-center align-y-center size-full radius-circle clip bg-over-media-0",

			backgroundStyle = if FFlagLuaAppInterstitialAdPlayerR5
				then { Color3 = tokens.Color.OverMedia.OverMedia_0.Color3, Transparency = transparency }
				else nil,

			GroupTransparency = animatedBinding:map(function(value: number)
				return 1 - value
			end),
		}, {
			Glyph = React.createElement(Icon, {
				name = props.isPlaying and "pause-large" or "play-large",

				size = if FFlagLuaAppInterstitialAdPlayerR5 then IconSize.XLarge else IconSize.Large,
				style = tokens.Color.Content.Emphasis,
			}),
		}),
	})
end

return PlaybackToggleIndicator