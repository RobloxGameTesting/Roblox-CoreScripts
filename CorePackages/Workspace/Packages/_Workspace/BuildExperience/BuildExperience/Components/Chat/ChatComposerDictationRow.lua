local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Components = require(parent.DictationCore.Components)
local ReactOtter = require(parent.ReactOtter)

local IconButton = Foundation.IconButton
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize
local useTokens = Foundation.Hooks.useTokens

local easingStyle = { 0.37, 0, 0.63, 1 }

local function useSecondsLeft(countdownSeconds)
	local value = if countdownSeconds ~= nil then countdownSeconds:getValue() else nil
	local state, setState = React.useState(value)
	React.useEffect(function()
		if countdownSeconds == nil then
			setState(nil)
			return nil
		end
		setState(countdownSeconds:getValue())
		return React.__subscribeToBinding(countdownSeconds, setState)
	end, { countdownSeconds })
	return state
end

local function usePulse(flag: boolean)
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0)
	React.useEffect(function()
		if not flag then
			fn((ReactOtter.instant(0)))
			return nil
		end

		local v = { duration = 0.5, easingStyle = easingStyle }
		local threads = {}
		for i = 0, 2 do
			local duration = i * 1
			table.insert(
				threads,
				task.delay(duration, function()
					fn((ReactOtter.ease(1, v)))
				end)
			)

			table.insert(
				threads,
				task.delay(duration + 0.5, function()
					fn((ReactOtter.ease(0, v)))
				end)
			)
		end

		return function()
			for _, thread in threads do
				pcall(task.cancel, thread)
			end
		end
	end, { flag })
	return animatedBinding
end

local function ChatComposerDictationRow(props)
	local tokens = useTokens()
	local secondsLeft = useSecondsLeft(props.countdownSeconds)
	local text
	if props.isRecording and secondsLeft ~= nil and secondsLeft > 1 and secondsLeft <= 4 then
		text = secondsLeft - 1
	end

	local v = props.isRecording and secondsLeft ~= nil and secondsLeft >= 1 and secondsLeft <= 3
	local pulse = usePulse(v)
	local shift_400 = tokens.Color.Shift.Shift_400
	local backgroundStyle = React.useMemo(function()
		return pulse:map(function(value: number)
			return { Color3 = shift_400.Color3, Transparency = 1 - value * (1 - shift_400.Transparency) }
		end)
	end, { pulse, shift_400 })

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = {
			["row align-y-center gap-xsmall"] = true,
			["size-full-0 auto-y"] = props.fillsWidth,
			["auto-xy"] = not props.fillsWidth,
		},
	}, {
		Cancel = React.createElement(IconButton, {
			LayoutOrder = 1,
			icon = IconName.X,
			isCircular = true,
			onActivated = props.onCancel,
			size = InputSize.Small,
			variant = ButtonVariant.Standard,
			testId = "ChatComposer.Dictation.Cancel",
		}),
		Waveform = React.createElement(View, {
			LayoutOrder = 2,
			Size = if props.fillsWidth
				then UDim2.fromOffset(0, tokens.Size.Size_600)
				else UDim2.fromOffset(tokens.Size.Size_2800, tokens.Size.Size_600),
			tag = props.fillsWidth and "fill" or nil,
		}, {
			Bars = React.createElement(Components.Waveform, {
				isActive = props.isRecording,
				audioDeviceInput = props.audioDeviceInput,
			}),
		}),
		Stop = React.createElement(
			View,
			{ LayoutOrder = 3, tag = "auto-xy" },
			{
				Button = if text ~= nil
					then React.createElement(View, {
						Size = UDim2.fromOffset(tokens.Size.Size_800, tokens.Size.Size_800),
						backgroundStyle = tokens.Color.ActionStandard.Background,
						onActivated = props.onStop,
						selection = { Selectable = true },
						tag = "row align-x-center align-y-center radius-circle",
						testId = "ChatComposer.Dictation.Stop",
					}, {
						Seconds = React.createElement(Text, {
							Text = tostring(text),
							textStyle = tokens.Color.ActionStandard.Foreground,
							tag = "auto-xy text-title-medium",
							testId = "ChatComposer.Dictation.Countdown",
						}),
					})
					else React.createElement(IconButton, {
						icon = IconName.StopSmall,
						isCircular = true,
						isDisabled = not props.isRecording,
						onActivated = props.onStop,
						size = InputSize.Small,
						variant = ButtonVariant.Standard,
						testId = "ChatComposer.Dictation.Stop",
					}),

				Pulse = if v
					then React.createElement(View, {
						Size = UDim2.fromOffset(tokens.Size.Size_800, tokens.Size.Size_800),
						backgroundStyle = backgroundStyle,
						ZIndex = 2,
						tag = "radius-circle",
						testId = "ChatComposer.Dictation.StopPulse",
					})
					else nil,
			}
		),

		Send = React.createElement(IconButton, {
			LayoutOrder = 4,
			icon = IconName.ArrowWideShortUp,
			isCircular = true,
			isDisabled = props.isSendDisabled,
			onActivated = props.onSend,
			size = InputSize.Small,
			variant = ButtonVariant.Emphasis,
			testId = "ChatComposer.Dictation.Send",
		}),
	})
end

return ChatComposerDictationRow