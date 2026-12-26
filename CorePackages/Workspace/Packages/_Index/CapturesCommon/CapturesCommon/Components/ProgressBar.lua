local parent = script.Parent.Parent
local parent2 = parent.Parent

local Foundation = require(parent2.Foundation)
local React = require(parent2.React)

local ButtonSize = Foundation.Enums.ButtonSize
local IconButton = Foundation.IconButton
local Text = Foundation.Text
local View = Foundation.View

local function formatTime(seconds: number): string -- 2 equivalent calls inferred from this helper
	local minutes = math.floor(seconds / 60)
	local seconds2 = math.floor(seconds % 60)
	return string.format("%02d:%02d", minutes, seconds2)
end

local function ProgressBar(props)
	local xScale = props.timePosition / props.timeLength
	local formattedTime = formatTime(props.timePosition) -- inferred equivalent call
	local formattedTime2 = formatTime(props.timeLength) -- inferred equivalent call
	local ref = React.useRef(nil)
	local state, setState = React.useState(0)

	React.useEffect(function()
		if not ref or not ref.current then
			return
		end

		local current = ref.current

		local inputBeganConnection = current.InputBegan:Connect(function(input)
			setState(input.Position.X)
		end)

		return function()
			inputBeganConnection:Disconnect()
		end
	end, {})

	local onActivated = React.useCallback(function()
		if not ref or not ref.current then
			return
		end

		local x = ref.current.AbsolutePosition.X
		local x2 = ref.current.AbsoluteSize.X

		props.onProgressBarActivated((state - x) / x2)
	end, { state, props.onProgressBarActivated })

	return React.createElement(View, {
		tag = {
			["align-x-center align-y-center col size-full-1400"] = true,
			["padding-medium"] = props.isFullScreen,
			["padding-x-medium"] = not props.isFullScreen,
		},
	}, {
		ProgressBarContainer = React.createElement(View, {
			LayoutOrder = 1,
			onActivated = onActivated,
			ref = ref,
			tag = "radius-small bg-over-media-0 size-full-200",
		}, {
			Progress = React.createElement(View, {
				Size = UDim2.fromScale(xScale, 1),
				tag = "radius-small bg-system-neutral",
			}),
		}),

		CTAContainer = React.createElement(
			View,
			{
				LayoutOrder = 2,
				isDisabled = true,
				tag = "row flex-between align-x-center align-y-center size-full-1000",
			},
			{
				PlayButton = React.createElement(IconButton, {
					icon = props.isPlaying and "icons/controls/media-pause-medium" or "icons/controls/media-play-medium",
					isDisabled = false,
					LayoutOrder = 1,
					onActivated = props.onPlayButtonActivated,
					size = ButtonSize.Medium,
				}),

				TimeText = if props.isTimeHidden
					then nil
					else React.createElement(Text, {
						LayoutOrder = 2,
						Text = string.format("%s / %s", formattedTime, formattedTime2),
						tag = "auto-xy text-body-large",
					}),

				MuteButton = React.createElement(IconButton, {
					icon = props.isMuted and "icons/controls/speakerMute" or "icons/controls/speaker",
					isDisabled = false,
					LayoutOrder = 3,
					onActivated = props.onMuteButtonActivated,
					size = ButtonSize.Medium,
				}),
			}
		),
	})
end

return ProgressBar