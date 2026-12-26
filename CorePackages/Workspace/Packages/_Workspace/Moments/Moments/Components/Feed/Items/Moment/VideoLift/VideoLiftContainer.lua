local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local VideoLiftView = require(script.Parent.VideoLiftView)
local useVideoLiftViewModel = require(script.Parent.useVideoLiftViewModel)

local function VideoLiftContainer(props)
	local videoLiftViewModel = useVideoLiftViewModel(props.feedItemId)
	return React.createElement(VideoLiftView, {
		size = videoLiftViewModel.size,
		position = videoLiftViewModel.position,
		mediaSurface = videoLiftViewModel.mediaSurface,
		onItemRectChanged = videoLiftViewModel.onItemRectChanged,
	}, props.children)
end

return VideoLiftContainer