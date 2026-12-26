local RunService = game:GetService("RunService")

local Package = script.Parent.Parent
local parent = Package.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ButtonSize = Foundation.Enums.ButtonSize
local Enums = Foundation.Enums
local IconButton = Foundation.IconButton
local StateLayerAffordance = Enums.StateLayerAffordance
local Image = Foundation.Image
local Text = Foundation.Text
local View = Foundation.View

local LoadableVideo = require(Package.Components.LoadableVideo)
local ProgressBar = require(Package.Components.ProgressBar)

local function getCurrent(videoRef) -- 7 equivalent calls inferred from this helper
	if typeof(videoRef) == "table" and videoRef.current ~= nil then
		return videoRef.current
	end
	return nil
end

local function MediaPlayer(props)
	local timePosition, setTimePosition = React.useState(0)
	local timeLength, setTimeLength = React.useState(0)
	local state, setState = React.useState(false)
	local isMuted, setIsMuted = React.useState(false)
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(true)

	React.useEffect(function()
		local current = getCurrent(props.videoRef) -- inferred equivalent call
		if not current then
			return
		end

		local playedConnection = current.Played:Connect(function()
			setState(false)
		end)

		local endedConnection = current.Ended:Connect(function()
			setState(true)
		end)

		local renderSteppedConnection = RunService.RenderStepped:Connect(function()
			setTimePosition(current.TimePosition)
		end)

		return function()
			renderSteppedConnection:Disconnect()
			playedConnection:Disconnect()
			endedConnection:Disconnect()
		end
	end, { props.videoRef, state3, state })

	local onLoaded = React.useCallback(function(p)
		local current = getCurrent(props.videoRef) -- inferred equivalent call
		if not current then
			return
		end

		setTimeLength(current.TimeLength)
		props.onLoaded(p)
	end, { props.onLoaded, props.videoRef })

	local onActivated = React.useCallback(function()
		setState3(not state3)
	end, { state3 })

	local onPlayButtonActivated = React.useCallback(function()
		local current = getCurrent(props.videoRef) -- inferred equivalent call
		if not current then
			return
		end

		if state then
			if math.abs(timePosition - timeLength) <= 0.1 then
				current.TimePosition = 0
			end
			current:Play()
			setState(false)
		else
			current:Pause()
			setState(true)
		end
	end, { state, props.videoRef, timePosition, timeLength })

	local onActivated2 = React.useCallback(function()
		if props.onExpandCallback then
			props.onExpandCallback()
		end

		setState2(not state2)
	end, { state2, props.onExpandCallback })

	local onProgressBarActivated = React.useCallback(function(x)
		local current = getCurrent(props.videoRef) -- inferred equivalent call
		if not current then
			return
		end

		current.TimePosition = current.TimeLength * x
	end, { props.videoRef })

	local onMuteButtonActivated = React.useCallback(function()
		if props.onMuteCallback then
			props.onMuteCallback()
		end
		local current = getCurrent(props.videoRef) -- inferred equivalent call
		if not current then
			return
		end

		current.Volume = if isMuted then 1 else 0
		setIsMuted(not isMuted)
	end, { isMuted, props.onMuteCallback, props.videoRef })

	local flag = not props.Playing and props.thumbnailImage ~= nil and props.thumbnailImage ~= ""
	local playing = (props.Video or props.VideoContent)
		and (props.Playing ~= nil and props.Playing or not props.thumbnailImage)
	return React.createElement(View, {
		tag = "shrink size-full",
		onActivated = onActivated,
		stateLayer = { affordance = StateLayerAffordance.None },
		ZIndex = props.ZIndex,
	}, {
		HeaderBarContainer = if getCurrent(props.videoRef) ~= nil and props.onExpandCallback and not props.isZooming and not state3 and not props.isOverlayDisabled -- inferred equivalent call
			then React.createElement(
				View,
				{
					tag = "anchor-top-center position-top-center size-full-0 auto-y padding-medium row align-x-right",
					ZIndex = 3,
				},
				{
					ExpandButton = React.createElement(IconButton, {
						icon = state2 and "icons/actions/previewShrink" or "icons/actions/previewExpand",
						isDisabled = false,
						LayoutOrder = 1,
						onActivated = onActivated2,
						size = ButtonSize.Medium,
					}),
				}
			)
			else nil,

		VideoPreview = if playing
			then React.createElement(LoadableVideo, {
				AnchorPoint = props.AnchorPoint,
				BackgroundTransparency = props.BackgroundTransparency,
				cornerRadius = props.cornerRadius,
				Looped = props.Looped,
				onLoaded = onLoaded,
				Playing = props.Playing,
				Position = props.Position,
				renderOnFailed = props.renderOnFailed,
				scaleType = props.scaleType,
				Size = props.Size,
				Video = props.Video,
				VideoContent = props.VideoContent,
				videoRef = props.videoRef,
			})
			else React.createElement(
				View,
				{ tag = "align-x-center align-y-center auto-xy items-center gap-medium" },
				{
					Text = React.createElement(Text, {
						Text = "No video to display",
						tag = "auto-xy",
					}),
				}
			),

		ProgressBarContainer = if getCurrent(props.videoRef) ~= nil and not props.isZooming and not state3 and not props.isOverlayDisabled -- inferred equivalent call
			then React.createElement(
				View,
				{ tag = "anchor-bottom-center position-bottom-center size-full-0 auto-y", ZIndex = 3 },
				{
					ProgressBar = React.createElement(ProgressBar, {
						isMuted = isMuted,
						isPlaying = not state,
						isTimeHidden = props.isTimeHidden,
						onMuteButtonActivated = onMuteButtonActivated,
						onPlayButtonActivated = onPlayButtonActivated,
						onProgressBarActivated = onProgressBarActivated,
						timePosition = timePosition,
						timeLength = timeLength,
					}),
				}
			)
			else nil,

		ShadowBlock = if not state3 and not props.isOverlayDisabled
			then React.createElement(View, {
				backgroundStyle = {
					Color3 = Color3.fromRGB(0, 0, 0),
					Transparency = 0.4,
				},
				stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
				tag = "size-full-full",
				ZIndex = 2,
			})
			else nil,

		ThumbnailImage = if flag
			then React.createElement(Image, {
				Image = props.thumbnailImage,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
			}, {
				UICorner = if props.cornerRadius
					then React.createElement("UICorner", {
						CornerRadius = UDim.new(0, props.cornerRadius),
					})
					else nil,
			})
			else nil,
	})
end

return MediaPlayer