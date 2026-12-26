local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local React = require(parent.React)
local AppAppLifecycleObserverService = require(parent.RoactServiceTags).AppAppLifecycleObserverService
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local VideoUtils = require(parent.VideoUtils)

local VideoPlayer = VideoUtils.VideoPlayer
local VideoPlaybackCoordinator = VideoUtils.VideoPlaybackCoordinator
local VideoPlaybackDetectionMethod = VideoUtils.VideoPlaybackDetectionMethod
local VideoPlaybackDetector = VideoUtils.VideoPlaybackDetector

local function SplitPaneEducationalTourVideo(props)
	local ref = React.useRef(nil)
	local shouldStartPlayback, setShouldStartPlayback = React.useState(false)
	local roactService = useRoactService(AppAppLifecycleObserverService)
	local state, setState = React.useState(true)

	React.useEffect(function()
		if roactService == nil then
			return
		end
		local onHideConnection = roactService.OnHide:Connect(function()
			setState(false)
		end)
		local onUnhideConnection = roactService.OnUnhide:Connect(function()
			setState(true)
		end)
		return function()
			onHideConnection:Disconnect()
			onUnhideConnection:Disconnect()
		end
	end, { roactService })

	local ref2 = React.useCallback(function(current)
		ref.current = current
	end, {})

	local xOffset = props.mediaWidth + 2

	local yOffset = math.ceil(xOffset / props.videoAspectRatio)
	local yOffset2 = yOffset - 1 - props.topRadius

	return React.createElement("Frame", {
		Name = "TourVideoPlayer",

		Size = UDim2.fromOffset(props.mediaWidth, yOffset2),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ref = ref2,
	}, {
		Viewport = React.createElement("Frame", {
			Position = UDim2.fromOffset(-1, -1),
			Size = UDim2.fromOffset(xOffset, yOffset),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			Player = React.createElement(VideoPlayer, {
				video = props.videoAssetId,
				shouldStartPlayback = shouldStartPlayback,
				muted = true,
				looped = true,
				Size = UDim2.fromScale(1, 1),
				ScaleType = Enum.ScaleType.Crop,
				cornerRadius = props.topRadius + 1,
				disableActivation = true,
				hideCenterPlayButton = true,
			}),
		}),
		PlaybackDetector = React.createElement(VideoPlaybackDetector, {
			videoKey = "SplitPaneEducationalTour",
			itemFrameRef = ref,
			playbackDetectionMethod = VideoPlaybackDetectionMethod.Selection,
			isHoverSupported = true,
			isHovered = state,
			isSelected = state,
			videoPlaybackCoordinator = VideoPlaybackCoordinator.default,
			onPlaybackChange = setShouldStartPlayback,
			videoDwellTimeInSec = 0,
			videoVisiblePercent = 0,
			isVideoEligible = true,
		}),
	})
end

return SplitPaneEducationalTourVideo