local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local React = require(parent.React)

local VideoEndReason = require(VideoUtils.Analytics.Enums).VideoEndReason

local function VideoHoverPlaybackDetector(data)
	React.useEffect(
		function()
			if data.isHovered then
				data.requestVideoPlayback(false)
			else
				data.cancelVideoPlayback(VideoEndReason.Unhovered)
			end
		end,
		{
			data.isHovered,
			data.requestVideoPlayback,
			data.cancelVideoPlayback,
		}
	)

	return nil
end

return VideoHoverPlaybackDetector