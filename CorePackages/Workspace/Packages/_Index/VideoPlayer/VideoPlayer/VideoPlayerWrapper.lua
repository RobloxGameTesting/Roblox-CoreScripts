local VideoPlayer = script:FindFirstAncestor("VideoPlayer")
local parent = VideoPlayer.Parent

local React = require(parent.React)
local ArgCheck = require(parent.ArgCheck)

local FFlagLuaAppInterstitialAdVideoUsage = require(VideoPlayer.Flags.FFlagLuaAppInterstitialAdVideoUsage)

local function VideoPlayerWrapper(props)
	local content = React.useMemo(function()
		return Content.fromUri(props.video)
	end, { props.video })

	local callback = React.useCallback(function()
		if props.onVideoLooped then
			props.onVideoLooped()
		end
	end, { props.onVideoLooped })

	local callback2 = React.useCallback(function()
		if props.onVideoEnded then
			props.onVideoEnded()
		end
	end, { props.onVideoEnded })

	React.useEffect(function()
		local current = props.videoPlayerRef.current
		local videoDisplayRefCurrent = props.videoDisplayRef.current
		ArgCheck.assert(
			current ~= nil and videoDisplayRefCurrent ~= nil,
			"VideoPlayerWrapper expects videoPlayer and videoDisplay refs to be set before wiring"
		)
		local wire = Instance.new("Wire")
		wire.SourceInstance = current
		wire.TargetInstance = videoDisplayRefCurrent
		wire.Parent = current

		local videoAudioOutput = Instance.new("AudioDeviceOutput")
		videoAudioOutput.Name = "VideoAudioOutput"
		videoAudioOutput.Parent = current

		local wire2 = Instance.new("Wire")
		wire2.SourceInstance = current
		wire2.TargetInstance = videoAudioOutput
		wire2.Parent = current

		return function()
			wire2:Destroy()
			videoAudioOutput:Destroy()
			wire:Destroy()
		end
	end, { props.videoPlayerRef, props.videoDisplayRef })

	return React.createElement("VideoPlayer", {
		Name = "VideoPlayer",
		VideoContent = content,
		Volume = if props.muted then 0 else 1,
		Looping = props.looped or false,
		InternalVideoUsage = if FFlagLuaAppInterstitialAdVideoUsage then props.internalVideoUsage else nil,
		[React.Event.DidLoop] = callback,
		[React.Event.DidEnd] = callback2,
		ref = props.videoPlayerRef,
	})
end

return VideoPlayerWrapper