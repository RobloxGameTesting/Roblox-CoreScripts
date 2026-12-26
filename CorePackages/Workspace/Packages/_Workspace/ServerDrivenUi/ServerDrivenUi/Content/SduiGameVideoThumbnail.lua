local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local SduiCoreSystem = require(parent.SduiCoreSystem)

local GameTile = require(parent.GameTile)
local TileVideoBlockingConfig = GameTile.TileVideoBlockingConfig

local VideoUtils = require(parent.VideoUtils)
local VideoEndReason = VideoUtils.AnalyticsEnums.VideoEndReason
local isVideoEligibleForPlayability = VideoUtils.isVideoEligibleForPlayability
local useCanDevicePlayVideoPreview = VideoUtils.useCanDevicePlayVideoPreview

local SduiVideoThumbnail = require(script.Parent.SduiVideoThumbnail)
local useSduiVideoAnalytics = require(parent.SduiSharedContent).useSduiVideoAnalytics

local FIntLuaAppGameTileVideoDwellTimeInSec = require(parent.SharedFlags).FIntLuaAppGameTileVideoDwellTimeInSec
local FIntLuaAppGameTileVideoVisiblePercent = require(parent.SharedFlags).FIntLuaAppGameTileVideoVisiblePercent
local FFlagLuaAppSduiFullBleedHero = require(parent.SharedFlags).FFlagLuaAppSduiFullBleedHero

local function SduiGameVideoThumbnail(props)
	local playabilityStore = DataHydration.Game.getPlayabilityStore(false)
	local playability = playabilityStore.getPlayability(props.universeId)
	local signalState = SignalsReact.useSignalState(playability.data)
	local signalState2 = SignalsReact.useSignalState(playability.status)
	local isReady = signalState2 == DataHydration.DataStatus.Ready

	local videoAnalytics = useSduiVideoAnalytics(props.analyticsContext, props.sduiContext.appPage, {
		source = "universe",
		sourceId = props.universeId,
		universeId = props.universeId,
		placeId = props.placeId,
	})

	local onVideoIneligible = React.useCallback(function(p: string?)
		if isReady then
			videoAnalytics.reportVideoEnd(nil, VideoEndReason.PlayabilityCheckFailed, p, -1)
		end
	end, { videoAnalytics, isReady })

	local state, setState = React.useState(false)

	local canDevicePlayVideoPreview = useCanDevicePlayVideoPreview(
		TileVideoBlockingConfig,
		props.universeId,
		props.sduiContext.appPage
	)

	local onPlaybackCandidate = React.useCallback(
		function()
			if not isReady then
				playabilityStore.fetchPlayability(props.universeId)
			end

			setState(canDevicePlayVideoPreview())
		end,
		{
			props.universeId,
			isReady,
			playabilityStore,
			canDevicePlayVideoPreview,
		}
	)

	return React.createElement(SduiVideoThumbnail, {
		sduiContext = props.sduiContext,
		videoPlayer = props.videoPlayer,
		imageComponent = props.imageComponent,
		videoPlaybackContext = props.sduiContext.videoPlaybackContext,
		isVideoEligible = isVideoEligibleForPlayability(isReady, signalState, nil) and state,
		onVideoIneligible = onVideoIneligible,
		onPlaybackCandidate = onPlaybackCandidate,
		videoAnalytics = videoAnalytics,
		videoDwellTimeInSec = FIntLuaAppGameTileVideoDwellTimeInSec,
		videoVisiblePercent = FIntLuaAppGameTileVideoVisiblePercent,
		isHovered = props.isHovered,
		isSelected = props.isSelected,
		cornerRadius = props.cornerRadius,
		playbackCandidateRef = props.playbackCandidateRef,
		isUserIntentModeAutoplayCandidate =
			if FFlagLuaAppSduiFullBleedHero then props.isUserIntentModeAutoplayCandidate else nil,
	})
end

return SduiGameVideoThumbnail