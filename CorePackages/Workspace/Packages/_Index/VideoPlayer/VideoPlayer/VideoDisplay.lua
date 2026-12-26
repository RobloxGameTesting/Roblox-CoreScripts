local VideoPlayer = script:FindFirstAncestor("VideoPlayer")
local parent = VideoPlayer.Parent

local RunService = game:GetService("RunService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local React = require(parent.React)
local ArgCheck = require(parent.ArgCheck)

local VideoPlayerWrapper = require(script.Parent.VideoPlayerWrapper)
local VideoLoadingState = require(script.Parent.VideoLoadingState)

local function VideoDisplay(props)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local videoPlayerRef = props.videoPlayerRef or ref2
	local ref3 = React.useRef(0)
	local ref4 = React.useRef(0)
	local ref5 = React.useRef(false)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(VideoLoadingState.Idle)
	local shouldStartPlayback = props.shouldStartPlayback or props.loadImmediately == true

	local ref6 = React.useRef(nil)
	ref6.current = props.onLoadingStateChanged
	local ref7 = React.useRef(nil)
	ref7.current = props.onVideoLoaded
	local ref8 = React.useRef(nil)
	ref8.current = props.onAspectRatioChanged
	local ref9 = React.useRef(nil)
	ref9.current = props.onVideoProgressChanged

	local ref10 = React.useRef(props.startPlaybackProgress)
	ref10.current = props.startPlaybackProgress
	local ref11 = React.useRef(false)

	local callback = React.useCallback(function(p)
		setState2(p)
		if ref6.current then
			ref6.current(p)
		end
	end, {})

	local onVideoLooped = React.useCallback(function()
		ref3.current += 1
		if props.onVideoLooped then
			props.onVideoLooped()
		end
	end, { props.onVideoLooped })

	React.useEffect(function()
		ref3.current = 0
		ref4.current = 0
		ref5.current = false
	end, { props.video })

	React.useEffect(function()
		local videoPlaybackStateRef = props.videoPlaybackStateRef
		if videoPlaybackStateRef == nil then
			return
		end

		local function current()
			local videoPlayerRefCurrent = videoPlayerRef.current
			if not videoPlayerRefCurrent then
				return nil
			end

			return {
				isPlaying = videoPlayerRefCurrent.IsPlaying,
				playbackPositionMs = math.round(math.max(0, videoPlayerRefCurrent.TimePosition) * 1000),
				videoLengthMs = if videoPlayerRefCurrent.TimeLength > 0
					then math.round(videoPlayerRefCurrent.TimeLength * 1000)
					else nil,
				loopCount = ref3.current,
				endedCount = ref4.current,
				audioLevel = math.clamp(videoPlayerRefCurrent.Volume * UserGameSettings.MasterVolume, 0, 1),
			}
		end
		videoPlaybackStateRef.current = current

		return function()
			if videoPlaybackStateRef.current == current then
				videoPlaybackStateRef.current = nil
			end
		end
	end, { props.videoPlaybackStateRef })

	React.useEffect(function()
		setState(false)
		if not shouldStartPlayback then
			callback(VideoLoadingState.Idle)
			return
		end
		local current = videoPlayerRef.current
		ArgCheck.assert(current ~= nil, "VideoDisplay expects videoPlayer ref to be set before loading")
		callback(VideoLoadingState.Loading)
		local flag = false
		task.spawn(function()
			local startTime = tick()
			local success, result = pcall(function()
				return current:LoadAsync()
			end)
			if flag then
				return
			end
			if not success or result ~= Enum.AssetFetchStatus.Success then
				callback(VideoLoadingState.Failed)
				return
			end
			local refCurrent = ref10.current
			if refCurrent ~= nil then
				current.TimePosition = math.clamp(refCurrent, 0, 1) * current.TimeLength
				ref11.current = true
			end
			if ref7.current then
				ref7.current(current.TimeLength, tick() - startTime)
			end
			local resolution = current.Resolution
			if ref8.current and resolution and resolution.Y > 0 then
				ref8.current(resolution.X / resolution.Y)
			end
			setState(true)
			callback(VideoLoadingState.Loaded)
		end)
		return function()
			flag = true
		end
	end, { props.video, shouldStartPlayback })

	local onVideoEnded = React.useCallback(function()
		ref5.current = true
		ref4.current += 1
		if props.onVideoEnded then
			props.onVideoEnded()
		end
	end, { props.onVideoEnded })

	React.useEffect(
		function()
			if not state then
				return
			end
			local current = videoPlayerRef.current
			ArgCheck.assert(current ~= nil, "VideoDisplay expects videoPlayer ref to be set before playback")
			if ref11.current then
				ref11.current = false
			elseif ref5.current and props.shouldStartPlayback then
				current.TimePosition = 0
				ref5.current = false
			elseif props.shouldStartPlayback and not props.preservePlaybackPosition then
				current.TimePosition = 0
			end

			if props.shouldStartPlayback then
				current:Play()
			else
				current:Pause()
			end
		end,
		{
			state,
			props.preservePlaybackPosition,
			props.shouldStartPlayback,
		}
	)

	React.useEffect(function()
		if not state then
			return
		end
		local current = videoPlayerRef.current
		ArgCheck.assert(current ~= nil, "VideoDisplay expects videoPlayer ref to be set before reporting progress")
		local renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local refCurrent = ref9.current
			if refCurrent then
				refCurrent(
					if current.TimeLength > 0 then current.TimePosition / current.TimeLength else 0
				)
			end
		end)
		return function()
			renderSteppedConnection:Disconnect()
		end
	end, { state })

	return React.createElement("Frame", {
		Size = props.Size,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = props.ZIndex,
		Selectable = false,
	}, {
		Corner = if props.cornerRadius
			then React.createElement("UICorner", {
				CornerRadius = UDim.new(0, props.cornerRadius),
			})
			else nil,

		Thumbnail = if props.thumbnail and props.thumbnail ~= ""
			then React.createElement("ImageLabel", {
				Image = props.thumbnail,
				Size = UDim2.fromScale(1, 1),
				ScaleType = props.ScaleType,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 1,
			}, {
				Corner = if props.cornerRadius
					then React.createElement("UICorner", {
						CornerRadius = UDim.new(0, props.cornerRadius),
					})
					else nil,
			})
			else nil,

		VideoDisplay = React.createElement("VideoDisplay", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScaleType = props.ScaleType,
			Visible = state2 ~= VideoLoadingState.Failed
				and (props.shouldStartPlayback or props.showVideoWhenPaused == true),
			ZIndex = 2,
			ref = ref,
		}, {
			Corner = if props.cornerRadius
				then React.createElement("UICorner", {
					CornerRadius = UDim.new(0, props.cornerRadius),
				})
				else nil,

			VideoPlayer = React.createElement(VideoPlayerWrapper, {
				video = props.video,
				muted = props.muted,
				looped = props.looped,
				internalVideoUsage = props.internalVideoUsage,
				videoPlayerRef = videoPlayerRef,
				videoDisplayRef = ref,
				onVideoLooped = onVideoLooped,
				onVideoEnded = onVideoEnded,
			}),
		}),
	})
end

return VideoDisplay