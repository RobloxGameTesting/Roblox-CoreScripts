local MediaGallery = script:FindFirstAncestor("MediaGallery")
local parent = MediaGallery.Parent

local React = require(parent.React)

local LoggingProtocol = require(parent.LoggingProtocol)

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local discoveryVideoPlayEvent = DiscoveryAnalytics.Events.discoveryVideoPlayEvent
local discoveryVideoEndEvent = DiscoveryAnalytics.Events.discoveryVideoEndEvent

local VideoUtils = require(parent.VideoUtils)
local VideoActions = VideoUtils.AnalyticsEnums.VideoActions
local VideoLogger = VideoUtils.VideoLogger

local reportWarning = DiscoveryAnalytics.Points.reportWarning

local FFlagLuaAppDiscoveryMomentVideoTelemetry = require(parent.SharedFlags).FFlagLuaAppDiscoveryMomentVideoTelemetry

local function useMediaGalleryVideoAnalytics(p: string, rootPlaceId: string?, dict)
	local reportVideoPlay = React.useCallback(function(key: number?, videoPlaybackSessionId: string?)
		if not key or not dict then
			return
		end

		local entry = dict[key]
		if not entry then
			reportWarning(LoggingProtocol.default, "EventLogging", "reportVideoPlay requires a valid entry")
			return
		end

		if not entry.videoId then
			reportWarning(LoggingProtocol.default, "EventLogging", "reportVideoPlay requires a valid videoAssetId")
		end

		discoveryVideoPlayEvent("GameDetails", {
			videoAssetId = entry.videoId,
			videoPlaybackSessionId = videoPlaybackSessionId or "INVALID_SESSION_ID",
			universeId = p,
			rootPlaceId = rootPlaceId,
			isMoment = if FFlagLuaAppDiscoveryMomentVideoTelemetry then entry.isMoment == true else nil,
		})
	end, { p, rootPlaceId, dict })

	local reportVideoLoad = React.useCallback(
		function(key: number?, playbackSessionId: string?, _: number, loadTime: number)
			if not key or not dict then
				return
			end

			local entry = dict[key]
			if not entry then
				reportWarning(LoggingProtocol.default, "EventLogging", "reportVideoLoad requires a valid entry")
				return
			end

			if not entry.videoId then
				reportWarning(LoggingProtocol.default, "EventLogging", "reportVideoLoad requires a valid videoAssetId")
			end

			VideoLogger.reportVideoAction(VideoActions.load, "GameDetails", {
				videoAssetId = entry.videoId,
				source = "MediaGallery",
				sourceId = p,
				playbackSessionId = playbackSessionId or "INVALID_SESSION_ID",
			}, { loadTime = loadTime })
		end,
		{ p, dict }
	)

	local reportVideoMute = React.useCallback(function(key: number?, playbackSessionId: string?, flag: boolean)
		if not key or not dict then
			return
		end

		local entry = dict[key]
		if not entry or not entry.videoId then
			return
		end

		VideoLogger.reportVideoAction(VideoActions.volume, "GameDetails", {
			videoAssetId = entry.videoId,
			source = "MediaGallery",
			sourceId = p,
			playbackSessionId = playbackSessionId or "INVALID_SESSION_ID",
			volumeLevel = if flag then 0 else 1,
		})
	end, { p, dict })

	local reportVideoEnd = React.useCallback(
		function(
			key: number?,
			endReason: string,
			videoPlaybackSessionId: string?,
			playbackTime: number,
			targetUniverseId: string?
		)
			if not key or not dict then
				return
			end

			local entry = dict[key]
			if not entry then
				reportWarning(LoggingProtocol.default, "EventLogging", "reportVideoEnd requires a valid entry")
				return
			end

			if not entry.videoId then
				reportWarning(LoggingProtocol.default, "EventLogging", "reportVideoEnd requires a valid videoAssetId")
			end

			discoveryVideoEndEvent("GameDetails", {
				videoAssetId = entry.videoId,
				videoPlaybackSessionId = videoPlaybackSessionId or "INVALID_SESSION_ID",
				endReason = endReason,
				playbackTime = playbackTime,
				universeId = p,
				rootPlaceId = rootPlaceId,
				targetUniverseId = targetUniverseId,
				isMoment = if FFlagLuaAppDiscoveryMomentVideoTelemetry then entry.isMoment == true else nil,
			})
		end,
		{ p, rootPlaceId, dict }
	)

	local result = React.useMemo(function()
		return {
			reportVideoPlay = reportVideoPlay,
			reportVideoLoad = reportVideoLoad,
			reportVideoMute = reportVideoMute,
			reportVideoEnd = reportVideoEnd,
		}
	end, { reportVideoPlay, reportVideoLoad, reportVideoMute, reportVideoEnd })

	return result
end

return useMediaGalleryVideoAnalytics