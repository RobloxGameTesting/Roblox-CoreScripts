local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local React = require(parent.React)

local FFlagLuaAppVideoPlayerTrimAndMusic = require(parent.SharedFlags).FFlagLuaAppVideoPlayerTrimAndMusic

local function VideoFrameWrapper(props)
	React.useEffect(function()
		local current = if props.videoFrameRef then props.videoFrameRef.current else nil

		return function()
			if current then
				current.Video = ""
			end
		end
	end, { props.videoFrameRef })

	return React.createElement("VideoFrame", {
		Size = UDim2.fromScale(1, 1),
		Video = if props.isPlaying then props.video else "",
		Playing = (not FFlagLuaAppVideoPlayerTrimAndMusic or not props.startPaused) and props.isPlaying,
		Looped = props.looped,
		Volume = props.volume,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = props.zIndex or 1,
		ref = props.videoFrameRef,
		[React.Event.Loaded] = props.onLoaded,
		[React.Event.DidLoop] = props.onLooped,
		[React.Event.Ended] = props.onEnded,
	}, {
		Corner = if props.cornerRadius
			then React.createElement("UICorner", {
				CornerRadius = UDim.new(0, props.cornerRadius),
			})
			else nil,
	})
end

return VideoFrameWrapper