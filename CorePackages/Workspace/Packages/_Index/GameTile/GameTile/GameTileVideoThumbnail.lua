local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local React = require(parent.React)
local VideoUtils = require(parent.VideoUtils)
local VideoPlayer = VideoUtils.VideoPlayer
local VideoPlaybackCoordinator = VideoUtils.VideoPlaybackCoordinator

local GameTileTypes = require(GameTile.GameTileTypes)

local FFlagLuaAppEdpMediaGalleryFullScreen = require(parent.SharedFlags).FFlagLuaAppEdpMediaGalleryFullScreen
local FFlagLuaAppVideoTileDisableActivation = require(parent.SharedFlags).FFlagLuaAppVideoTileDisableActivation
local FFlagLuaAppVideoTileHideCenterPlayButton = require(parent.SharedFlags).FFlagLuaAppVideoTileHideCenterPlayButton
local FFlagLuaAppHomeMomentVideoFallback = require(parent.SharedFlags).FFlagLuaAppHomeMomentVideoFallback

local function GameTileVideoThumbnail(props)
	local onVideoLoaded = React.useCallback(
		function(a: number, b: number)
			if props.videoAnalytics then
				props.videoAnalytics.reportVideoLoad(
					props.itemIndex,
					if props.videoPlaybackCoordinator then props.videoPlaybackCoordinator.currentPlaybackSessionId else VideoPlaybackCoordinator.default.currentPlaybackSessionId,
					a,
					b
				)
			end
		end,
		{
			props.itemIndex,
			props.videoAnalytics,
			props.videoPlaybackCoordinator,
		}
	)

	local onVideoLooped = React.useCallback(
		function()
			if props.videoAnalytics then
				props.videoAnalytics.reportVideoLoop(
					props.itemIndex,
					if props.videoPlaybackCoordinator then props.videoPlaybackCoordinator.currentPlaybackSessionId else VideoPlaybackCoordinator.default.currentPlaybackSessionId
				)
			end
		end,
		{
			props.itemIndex,
			props.videoAnalytics,
			props.videoPlaybackCoordinator,
		}
	)

	local videoAnalyticsContext = React.useMemo(function()
		return {
			videoAnalyticsData = {
				source = "universe",
				sourceId = props.universeId,
			},
			getPlaybackSessionId = function()
				if props.videoPlaybackCoordinator then
					return props.videoPlaybackCoordinator.currentPlaybackSessionId
				end
				return VideoPlaybackCoordinator.default.currentPlaybackSessionId
			end,
		}
	end, { props.universeId, props.videoPlaybackCoordinator })

	return React.createElement(VideoPlayer, {
		video = props.video,
		accessContext = if FFlagLuaAppHomeMomentVideoFallback then props.accessContext else nil,
		thumbnail = props.image,
		shouldStartPlayback = props.playing,
		muted = true,
		looped = props.looped,
		Size = props.Size,
		ScaleType = if props.isTileContained then Enum.ScaleType.Tile else nil,
		ZIndex = props.ZIndex,
		cornerRadius = props.cornerRadius,
		hideCenterPlayButton = if FFlagLuaAppVideoTileHideCenterPlayButton then true else nil,
		disableActivation = if FFlagLuaAppVideoTileDisableActivation then true else nil,
		onVideoLoaded = onVideoLoaded,
		onVideoLooped = onVideoLooped,
		onVideoPlayerActivated = if FFlagLuaAppVideoTileDisableActivation then nil
			elseif FFlagLuaAppEdpMediaGalleryFullScreen then props.onActivated
			else nil,
		videoAnalyticsContext = videoAnalyticsContext,
	})
end

return GameTileVideoThumbnail