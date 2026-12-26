local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local IconButton = Foundation.IconButton
local Slider = Foundation.Slider
local Text = Foundation.Text
local View = Foundation.View

local PlayLarge = BuilderIcons.Icon.PlayLarge
local PauseLarge = BuilderIcons.Icon.PauseLarge
local Speaker = BuilderIcons.Icon.Speaker
local SpeakerSlash = BuilderIcons.Icon.SpeakerSlash
local TwoArrowsFromCenter = BuilderIcons.Icon.TwoArrowsFromCenter
local TwoArrowsToCenter = BuilderIcons.Icon.TwoArrowsToCenter

local GradientBackdrop = MomentsCommon.Components.GradientBackdrop

local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useTokens = Foundation.Hooks.useTokens
local useSignalBinding = SignalsReact.useSignalBinding
local useSignalState = SignalsReact.useSignalState

local getFormatTime = require(MomentsCreation.Utils.getFormatTime)

local function PlaybackControls(props)
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local playback = props.preview.playback

	local size, setSize = React.useBinding(UDim2.fromScale(1, 0))
	local ref = React.useRef(false)

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p): number
			local duration = playback.getDuration(p)
			if duration <= 0 then
				return 0
			end
			return math.clamp(playback.getPosition(p) / duration, 0, 1)
		end)
	end, { playback })
	local signalBinding = useSignalBinding(computed)

	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			return `{getFormatTime(playback.getPosition(p))} / {getFormatTime(playback.getDuration(p))}`
		end)
	end, { playback })
	local text = useSignalBinding(computed2)

	local signalState = useSignalState(playback.getIsPlaying)
	local signalState2 = useSignalState(playback.getIsMuted)

	local onDragStarted = React.useCallback(function()
		if playback.getIsPlaying(false) then
			ref.current = true
			playback.toggle()
		end
	end, { playback })

	local onDragEnded = React.useCallback(function()
		if ref.current and not playback.getIsPlaying(false) then
			playback.toggle()
		end
		ref.current = false
	end, { playback })

	local onSeek = props.onSeek
	local onValueChanged = React.useCallback(function(x: number)
		local product = x * playback.getDuration(false)
		playback.seek(product)
		if onSeek then
			onSeek(product)
		end
	end, { playback, onSeek })

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setSize(UDim2.new(0, guiObject.AbsoluteSize.X, 1, 0))
	end, {})

	local onActivated = React.useCallback(function()
		playback.toggle()
	end, { playback })

	local onActivated2 = React.useCallback(function()
		playback.toggleMute()
	end, { playback })

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "size-full-0 auto-y",
	}, {
		GradientBackdrop = React.createElement(GradientBackdrop, {
			color3 = tokens.Color.Common.Scrim.Color3,
			rotation = 270,
			size = size,
		}),

		Controls = React.createElement(View, {
			LayoutOrder = 1,
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			tag = "col gap-xxsmall size-full-0 auto-y",
			padding = {
				bottom = UDim.new(0, tokens.Padding.Medium),
				left = UDim.new(0, math.max(deviceInsets.left, tokens.Padding.Large)),
				right = UDim.new(0, math.max(deviceInsets.right, tokens.Padding.Large)),
			},
		}, {
			Slider = React.createElement(Slider, {
				value = signalBinding,
				size = Foundation.Enums.InputSize.XSmall,
				knobVisibility = Foundation.Enums.Visibility.None,
				variant = Foundation.Enums.SliderVariant.Standard,
				onValueChanged = onValueChanged,
				onDragStarted = onDragStarted,
				onDragEnded = onDragEnded,
				LayoutOrder = 1,
			}),

			ControlBar = React.createElement(
				View,
				{ tag = "size-full-0 auto-y", LayoutOrder = 2 },
				{
					LeftControlButtons = React.createElement(
						View,
						{ tag = "row gap-xsmall position-top-left anchor-top-left auto-xy", LayoutOrder = 1 },
						{
							PlaybackToggle = React.createElement(IconButton, {
								icon = if signalState then PauseLarge else PlayLarge,
								onActivated = onActivated,
								size = Foundation.Enums.InputSize.Small,
								LayoutOrder = 1,
							}),

							MuteToggle = React.createElement(IconButton, {
								icon = if signalState2 then SpeakerSlash else Speaker,
								onActivated = onActivated2,
								size = Foundation.Enums.InputSize.Small,
								LayoutOrder = 2,
							}),
						}
					),

					DurationDisplay = React.createElement(Text, {
						LayoutOrder = 2,
						tag = "position-center-center anchor-center-center auto-xy text-body-medium content-emphasis",
						Text = text,
					}),

					RightControlButtons = React.createElement(
						View,
						{ tag = "row gap-xsmall position-top-right anchor-top-right auto-xy", LayoutOrder = 3 },
						{
							FitModeToggle = React.createElement(IconButton, {
								icon = if props.isFitMode then TwoArrowsFromCenter else TwoArrowsToCenter,
								onActivated = props.toggleFitMode,
								size = Foundation.Enums.InputSize.Small,
								LayoutOrder = 1,
							}),
						}
					),
				}
			),
		}),
	})
end

return PlaybackControls