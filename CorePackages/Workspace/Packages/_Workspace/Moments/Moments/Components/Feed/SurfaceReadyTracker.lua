local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local SignalsReact = require(parent.SignalsReact)

local useMomentMediaController = MomentsCommon.Media.useMomentMediaController
local useMomentsSurfaceReadyTracking = MomentsCommon.Performance.useMomentsSurfaceReadyTracking

local FeedTypes = require(script.Parent.FeedTypes)

local function SurfaceReadyTracker(p)
	local pager = p.pager

	local signalState = SignalsReact.useSignalState(pager.getCurrentItem)

	local momentId
	if signalState ~= nil and signalState.kind == "moment" then
		momentId = signalState.moment.momentId
	end

	local isVideo = signalState ~= nil
		and signalState.kind == "moment"
		and signalState.moment.metadata.captureType == Enum.CaptureType.Video

	local momentMediaController = useMomentMediaController(momentId or "")

	useMomentsSurfaceReadyTracking({
		controller = if momentId then momentMediaController else nil,
		isVideo = isVideo,
		enabled = momentId ~= nil,
	})

	return nil
end

return SurfaceReadyTracker