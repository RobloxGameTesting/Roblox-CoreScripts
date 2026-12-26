local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local PageContext = require(parent.AppPageShell).PageContext
local ScrollDetector = require(parent.ScrollTelemetry).ScrollDetector
local VideoUtils = require(parent.VideoUtils)
local ViewportVideoAutoplaySync = VideoUtils.ViewportVideoAutoplaySync
local useFeedVideoScrollCallbacks = require(SduiSharedUtilities.hooks.useFeedVideoScrollCallbacks)

local function SduiListVideoAutoplay(props)
	local verticalScrollingFrameRef = React.useContext(PageContext).verticalScrollingFrameRef
	local viewportVideoAutoplayController = props.viewportVideoAutoplayController

	local onScrollStart, onScrollSettled = useFeedVideoScrollCallbacks(viewportVideoAutoplayController)

	return React.createElement(React.Fragment, nil, {
		ViewportVideoAutoplaySync = React.createElement(ViewportVideoAutoplaySync, {
			viewportAutoplayController = viewportVideoAutoplayController,
			scrollingFrameRef = verticalScrollingFrameRef,
		}),
		ScrollDetector = React.createElement(ScrollDetector, {
			scrollingFrameRef = verticalScrollingFrameRef,
			onScrollStart = onScrollStart,
			onScrollSettled = onScrollSettled,
		}),
	})
end

return SduiListVideoAutoplay