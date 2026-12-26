local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local function useDelayedFalse(signalState: boolean, duration: number)
	local state, setState = React.useState(signalState)

	React.useEffect(function()
		if signalState then
			setState(true)
			return
		end

		local thread = task.delay(duration, function()
			setState(false)
		end)

		return function()
			task.cancel(thread)
		end
	end, { signalState, duration })

	return state
end

local function useOscillatingWidth(delayedFalse: boolean, p: number, p2: number)
	local state, setState = React.useState(p2)

	React.useEffect(function()
		if not delayedFalse then
			setState(p2)
			return
		end

		local thread
		local function scheduleNext() -- 1 equivalent call inferred from this helper
			thread = task.delay(0.15, function()
				local sum = p + math.random() * (p2 - p)
				setState(sum)
				scheduleNext()
			end)
		end
		scheduleNext() -- inferred equivalent call

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { delayedFalse, p, p2 })

	return if delayedFalse then state else p2
end

local function VoiceSpeakingIcon(props)
	local tokens = useTokens()
	local time_1000 = tokens.Time.Time_1000
	local signalState = SignalsReact.useSignalState(props.isSpeakingSignal)

	local delayedFalse = useDelayedFalse(signalState, time_1000)
	local oscillatingWidth = useOscillatingWidth(delayedFalse, 0.2, 1)

	return React.createElement(View, {
		tag = "auto-xy",
		LayoutOrder = props.layoutOrder,
	}, {
		GreenFilledIconContainer = if delayedFalse
			then React.createElement("Frame", {
				ClipsDescendants = true,
				Size = UDim2.fromScale(oscillatingWidth, 1),
				BackgroundTransparency = 1,
				ZIndex = 2,
			}, {
				GreenFilledIcon = React.createElement(Icon, {
					name = IconName.Speaker,
					variant = IconVariant.Filled,
					style = tokens.Color.System.Success,
				}),
			})
			else nil,

		Icon = React.createElement(Icon, {
			name = IconName.Speaker,
			style = tokens.Color.Content.Default,
		}),
	})
end

return React.memo(VoiceSpeakingIcon)