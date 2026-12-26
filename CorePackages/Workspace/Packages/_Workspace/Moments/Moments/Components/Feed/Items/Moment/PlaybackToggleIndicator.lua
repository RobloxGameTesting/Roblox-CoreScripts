local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local MomentContext = require(script.Parent.MomentContext)
local PlayButtonMuteToggle = require(script.Parent.PlayButtonMuteToggle)
local PlaybackToggleIndicatorLayout = require(script.Parent.PlaybackToggleIndicatorLayout)
local getFeedMuteVariant = require(Moments.Components.FeedMuteToggle.getFeedMuteVariant)
local playbackToggleIndicatorMachine = require(script.Parent.playbackToggleIndicatorMachine)
local useIsPlaying = require(Moments.Hooks.useIsPlaying)
local useSignalState = SignalsReact.useSignalState

local Icon = Foundation.Icon
local View = Foundation.View
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens
local usePreferences = Foundation.Hooks.usePreferences

local CIRCLE_SIZE = PlaybackToggleIndicatorLayout.CIRCLE_SIZE

local options = { frequency = 4, dampingRatio = 1 }
local options2 = { duration = 0.15, easingStyle = Enum.EasingStyle.Quad }
local ZINDEX = PlaybackToggleIndicatorLayout.ZINDEX

local function defaultSchedule(p: number, callback)
	local thread = task.delay(p / 1000, callback)
	return function()
		task.cancel(thread)
	end
end

local function PlaybackToggleIndicator(props)
	local moment = MomentContext.useMoment()
	local controller = moment.controller
	local tokens = useTokens()
	local reducedMotion = usePreferences().reducedMotion

	local mounted, setMounted = React.useState(false)
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0)

	local isPlaying = useIsPlaying()
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if controller == nil then
				return "Idle"
			end
			return controller.getState(p).readiness
		end)
	end, { controller })
	local signalState = useSignalState(computed)

	local ref = React.useRef(nil)
	function ref.current(kind: string)
		local v
		if reducedMotion then
			v = ReactOtter.instant(if kind == "enter" then 1 else 0)
		elseif kind == "enter" then
			v = ReactOtter.spring(1, options)
		else
			v = ReactOtter.ease(0, options2)
		end

		fn(v)
	end

	local ref2 = React.useRef(nil)
	ref2.current = props.scheduleOverride or defaultSchedule

	local result = React.useMemo(function()
		return playbackToggleIndicatorMachine(
			{ dwellMs = 800, exitDurationMs = 150 },
			{
				schedule = function(p: number, callback)
					return ref2.current(p, callback)
				end,
				setMounted = setMounted,
				animate = function(p)
					ref.current(p)
				end,
			}
		)
	end, {})

	React.useEffect(function()
		return function()
			result.dispose()
		end
	end, { result })

	React.useEffect(function()
		if controller == nil then
			return
		end
		local lastUserToggleNonce
		local effect = Signals.createEffect(function(p)
			local userToggleNonce = controller.getUserToggleNonce(p)
			if lastUserToggleNonce == nil then
				lastUserToggleNonce = userToggleNonce
				return
			end
			if userToggleNonce == lastUserToggleNonce then
				return
			end
			lastUserToggleNonce = userToggleNonce
			result.notifyUserToggle()
		end)
		return effect
	end, { controller, result })

	local flag = signalState == "Ready" and not isPlaying
	if not mounted and not flag then
		return nil
	end

	local scale = animatedBinding:map(function(value: number): number
		if flag then
			return 1
		end
		return value * 0.25 + 0.75
	end)

	local groupTransparency = animatedBinding:map(function(value: number): number
		if flag then
			return 0
		end
		return 1 - value
	end)

	return React.createElement(View, {
		tag = "position-center-center anchor-center-center",
		Size = UDim2.fromOffset(CIRCLE_SIZE, CIRCLE_SIZE),
		BackgroundTransparency = 1,
		scale = scale,
		ZIndex = ZINDEX,
	}, {
		Circle = React.createElement(View, {
			tag = "row align-x-center align-y-center size-full radius-circle clip bg-over-media-0",
			GroupTransparency = groupTransparency,
		}, {
			Glyph = React.createElement(Icon, {
				name = if isPlaying then IconName.PauseLarge else IconName.PlayLarge,
				size = IconSize.Large,
				style = tokens.Color.Content.Emphasis,
			}),
		}),

		MuteToggle =
			if getFeedMuteVariant() == "PlayButton" and flag then React.createElement(PlayButtonMuteToggle) else nil,
	})
end

return PlaybackToggleIndicator