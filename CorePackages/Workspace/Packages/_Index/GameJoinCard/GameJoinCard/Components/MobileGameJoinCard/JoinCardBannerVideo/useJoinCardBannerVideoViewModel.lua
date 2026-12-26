local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local HttpService = game:GetService("HttpService")

local React = require(parent.React)
local useNavigationFocus = require(parent.Navigation).useNavigationFocus
local VideoUtils = require(parent.VideoUtils)
local VideoLogger = VideoUtils.VideoLogger
local VideoPlaybackCoordinator = VideoUtils.VideoPlaybackCoordinator
local VideoActions = VideoUtils.AnalyticsEnums.VideoActions
local VideoEndReason = VideoUtils.AnalyticsEnums.VideoEndReason

local useAppLifecycleCallbacks = require(GameJoinCard.Hooks.useAppLifecycleCallbacks)
local JoinCardBannerVideoView = require(script.Parent.JoinCardBannerVideoView)

local function useJoinCardBannerVideoViewModel(props)
	local navigationFocus = useNavigationFocus()
	local state, setState = React.useState(false)

	local v = if props.videoPlaybackContext
		then props.videoPlaybackContext.videoPlaybackCoordinator
		else VideoPlaybackCoordinator.default
	local viewportVideoAutoplayController =
		if props.videoPlaybackContext then props.videoPlaybackContext.viewportVideoAutoplayController else nil

	local playingVideoKey = "game_join_card_banner_video_" .. props.videoId
	local state2, setState2 = React.useState(function()
		return v.playingVideoKey == playingVideoKey
	end)
	local shouldStartPlayback = navigationFocus and state2

	React.useEffect(function()
		local function onPlayingVideoChanged(playingVideoKey2: string?) -- 1 equivalent call inferred from this helper
			setState2(playingVideoKey2 == playingVideoKey)
		end

		local changedConnection = v.changed:connect(onPlayingVideoChanged)
		onPlayingVideoChanged(v.playingVideoKey) -- inferred equivalent call

		return function()
			changedConnection:disconnect()
		end
	end, { v, playingVideoKey })

	local callback = React.useCallback(function()
		if v.playingVideoKey == playingVideoKey then
			return
		end
		v:reset(VideoEndReason.OverlayTakeover)
		v:requestPlayback(playingVideoKey, false, 0)
	end, { v, playingVideoKey })

	local callback2 = React.useCallback(function()
		v:cancelPlayback(playingVideoKey, VideoEndReason.AppBackgrounded)
	end, { v, playingVideoKey })

	React.useEffect(function()
		if not navigationFocus then
			return nil
		end

		callback()

		local thread
		local changedConnection = v.changed:connect(function(p: string?)
			if p == nil or p == playingVideoKey or thread ~= nil then
				return
			end
			thread = task.defer(function()
				thread = nil
				local playingVideoKey2 = v.playingVideoKey
				if playingVideoKey2 ~= nil and playingVideoKey2 ~= playingVideoKey then
					callback()
				end
			end)
		end)

		return function()
			changedConnection:disconnect()
			if thread ~= nil then
				task.cancel(thread)
			end

			v:cancelPlayback(playingVideoKey, VideoEndReason.OverlayTakeover)
		end
	end, { v, playingVideoKey, navigationFocus, callback })

	useAppLifecycleCallbacks(
		if navigationFocus then callback2 else nil,
		if navigationFocus then callback else nil
	)

	React.useEffect(function()
		if viewportVideoAutoplayController == nil then
			return nil
		end

		return function()
			viewportVideoAutoplayController:reset("gameJoinCardClosed")
			viewportVideoAutoplayController:forceScheduleInitialWinnerUpdate()
		end
	end, { viewportVideoAutoplayController })

	local playbackSessionId = React.useMemo(function()
		return HttpService:GenerateGUID(false)
	end, { props.videoId, shouldStartPlayback })

	React.useEffect(function()
		setState(false)
	end, { props.videoId, shouldStartPlayback })

	local videoAnalyticsContext = React.useMemo(function()
		return {
			videoAnalyticsData = {
				source = "GameJoinCard",
				sourceId = props.universeId,
			},
			getPlaybackSessionId = function()
				return playbackSessionId
			end,
		}
	end, { props.universeId, playbackSessionId })

	local onVideoLoaded = React.useCallback(function(videoAssetDuration: number, loadTime: number)
		setState(true)
		VideoLogger.reportVideoAction(VideoActions.load, "GameJoinCard", {
			videoAssetId = props.videoId,
			source = "GameJoinCard",
			sourceId = props.universeId,
			playbackSessionId = playbackSessionId,
			videoAssetDuration = videoAssetDuration,
			isVisible = true,
			isAudible = false,
			volumeLevel = 0,
		}, { loadTime = loadTime })
	end, { props.videoId, props.universeId, playbackSessionId })

	return {
		video = `rbxassetid://{props.videoId}`,
		shouldStartPlayback = shouldStartPlayback,
		isVisible = shouldStartPlayback and state,
		Size = props.Size,
		cornerRadius = props.cornerRadius,
		ZIndex = props.ZIndex,
		onActivated = props.onActivated,
		videoAnalyticsContext = videoAnalyticsContext,
		onVideoLoaded = onVideoLoaded,
	}
end

return useJoinCardBannerVideoViewModel