local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent

local DiscoveryTypes = require(parent.DiscoveryTypes)
local React = require(parent.React)

local mutedError = require(parent.Loggers).mutedError
local videoActions = require(parent.VideoUtils).AnalyticsEnums.VideoActions
local VideoLogger = require(parent.VideoUtils).VideoLogger
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local GameTileTypes = require(GameTile.GameTileTypes)
local getGameTileLayoutData = require(GameTile.getGameTileLayoutData)
local getLayoutDataVideo = require(GameTile.getLayoutDataVideo)

local DiscoveryAnalytics = require(GameTile.Parent.DiscoveryAnalytics)
local discoveryVideoEndEvent = DiscoveryAnalytics.Events.discoveryVideoEndEvent
local discoveryVideoLoadEvent = DiscoveryAnalytics.Events.discoveryVideoLoadEvent
local discoveryVideoLoopEvent = DiscoveryAnalytics.Events.discoveryVideoLoopEvent
local discoveryVideoPlayEvent = DiscoveryAnalytics.Events.discoveryVideoPlayEvent
local FFlagLuaAppEnableNxMRoduxApportioning = require(parent.SharedFlags).FFlagLuaAppEnableNxMRoduxApportioning
local FFlagLuaAppHomeMomentVideoFallback = require(parent.SharedFlags).FFlagLuaAppHomeMomentVideoFallback
local FFlagLuaAppDiscoveryMomentVideoTelemetry = require(parent.SharedFlags).FFlagLuaAppDiscoveryMomentVideoTelemetry

local OmniRecommendationsContentType = DiscoveryTypes.OmniRecommendationsContentType

local function getGameSortId(p, flag: boolean) -- 1 equivalent call inferred from this helper
	if p ~= nil then
		if flag then
			return p.topicId
		end
		return p.gameSetTypeId
	end

	return nil
end

local function getVideoAssetId(p, gameSortId: string?) -- 4 equivalent calls inferred from this helper
	if p and p.primaryWideVideoAssetId then
		return p.primaryWideVideoAssetId
	end

	if FFlagLuaAppEnableNxMRoduxApportioning and p and p.primaryVideoAssetId then
		return p.primaryVideoAssetId
	end

	local gameTileLayoutData = getGameTileLayoutData(p, gameSortId)

	if FFlagLuaAppHomeMomentVideoFallback then
		local layoutDataVideo = getLayoutDataVideo(gameTileLayoutData)
		return layoutDataVideo and layoutDataVideo.assetId
	end
	return gameTileLayoutData
		and gameTileLayoutData.primaryMediaAsset
		and gameTileLayoutData.primaryMediaAsset.wideVideoAssetId
end

local function getVideoAssetIdAndIsMoment(p, gameSortId: string?) -- 4 equivalent calls inferred from this helper
	if FFlagLuaAppEnableNxMRoduxApportioning and p and p.primaryVideoAssetId then
		return p.primaryVideoAssetId, false
	end

	local gameTileLayoutData = getGameTileLayoutData(p, gameSortId)
	local layoutDataVideo = getLayoutDataVideo(gameTileLayoutData, p and p.primaryWideVideoAssetId)

	return layoutDataVideo and layoutDataVideo.assetId, layoutDataVideo ~= nil and layoutDataVideo.isMoment == true
end

local function useVideoAnalytics(p, flag: boolean, pageContext: string, sortPos: number, list)
	local gameSortId = getGameSortId(p, flag) -- inferred equivalent call
	local reportVideoPlay = React.useCallback(function(key: number?, videoPlaybackSessionId: string?)
		if key ~= nil and list ~= nil then
			local item = list[key]
			if not item then
				mutedError("reportVideoPlay requires a valid entry")
			end
			local videoAssetId
			local v
			if FFlagLuaAppDiscoveryMomentVideoTelemetry then
				videoAssetId, v = getVideoAssetIdAndIsMoment(item, gameSortId) -- inferred equivalent call
			else
				videoAssetId = getVideoAssetId(item, gameSortId) -- inferred equivalent call
			end
			if not videoAssetId then
				mutedError("reportVideoPlay requires a valid videoAssetId")
			end

			discoveryVideoPlayEvent(pageContext, {
				videoAssetId = videoAssetId,
				videoPlaybackSessionId = videoPlaybackSessionId or "INVALID_SESSION_ID",
				universeId = item.universeId,
				rootPlaceId = item.placeId,
				gameSetTypeId = gameSortId,
				sortPos = sortPos,
				nativeAdData = item.adId,
				tileType = item.componentType,
				contentType = item.contentType,
				isMoment = if FFlagLuaAppDiscoveryMomentVideoTelemetry then v else nil,
			})
		end
	end, { pageContext, list, gameSortId, sortPos })

	local reportVideoLoad = React.useCallback(
		function(index: number?, value: string?, totalDuration: number, loadTime: number)
			if index ~= nil and list ~= nil then
				local item = list[index]
				if not item then
					mutedError("reportVideoLoad requires a valid entry")
				end
				local videoAssetId
				local v
				if FFlagLuaAppDiscoveryMomentVideoTelemetry then
					videoAssetId, v = getVideoAssetIdAndIsMoment(item, gameSortId) -- inferred equivalent call
				else
					videoAssetId = getVideoAssetId(item, gameSortId) -- inferred equivalent call
				end
				if not videoAssetId then
					mutedError("reportVideoLoad requires a valid videoAssetId")
				end

				local isAdLink
				if FFlagLuaAppEnableNxMRoduxApportioning then
					isAdLink = item.contentType == OmniRecommendationsContentType.AdLink
				end

				if not item.universeId and not isAdLink then
					DiscoveryEventErrorLogger.reportError(
						"UnifiedVideoEngagementEvent_MissingUniverseId",
						`reportVideoLoad: entry at index {index} is missing universeId for unified "load" on page "{pageContext}"`,
						{
							index = index,
							pageContext = pageContext,
							gameSortId = gameSortId,
							placeId = item.placeId,
							videoAssetId = videoAssetId,
						}
					)
				end

				discoveryVideoLoadEvent(pageContext, {
					videoAssetId = videoAssetId,
					videoPlaybackSessionId = value or "INVALID_SESSION_ID",
					totalDuration = totalDuration,
					loadTime = loadTime,
					universeId = item.universeId,
					rootPlaceId = item.placeId,
					gameSetTypeId = gameSortId,
					sortPos = sortPos,
					nativeAdData = item.adId,
					tileType = item.componentType,
					contentType = item.contentType,
					isMoment = if FFlagLuaAppDiscoveryMomentVideoTelemetry then v else nil,
				})

				if FFlagLuaAppEnableNxMRoduxApportioning then
					if videoAssetId and (isAdLink or item.universeId) then
						VideoLogger.reportVideoAction(videoActions.load, pageContext, {
							videoAssetId = videoAssetId,
							source = isAdLink and "adLink" or "universe",
							sourceId = if isAdLink then tostring(item.clickoutUrl) else tostring(item.universeId),
							playbackSessionId = value or "INVALID_SESSION_ID",
						}, { loadTime = loadTime })
					end
				elseif item.universeId and videoAssetId then
					VideoLogger.reportVideoAction(videoActions.load, pageContext, {
						videoAssetId = videoAssetId,
						source = "universe",
						sourceId = tostring(item.universeId),
						playbackSessionId = value or "INVALID_SESSION_ID",
					}, { loadTime = loadTime })
				end
			end
		end,
		{ pageContext, list, gameSortId, sortPos }
	)

	local reportVideoLoop = React.useCallback(function(key: number?, videoPlaybackSessionId: string?)
		if key ~= nil and list ~= nil then
			local item = list[key]
			if not item then
				mutedError("reportVideoLoop requires a valid entry")
			end
			local videoAssetId
			local v
			if FFlagLuaAppDiscoveryMomentVideoTelemetry then
				videoAssetId, v = getVideoAssetIdAndIsMoment(item, gameSortId) -- inferred equivalent call
			else
				videoAssetId = getVideoAssetId(item, gameSortId) -- inferred equivalent call
			end
			if not videoAssetId then
				mutedError("reportVideoLoop requires a valid videoAssetId")
			end

			discoveryVideoLoopEvent(pageContext, {
				videoAssetId = videoAssetId,
				videoPlaybackSessionId = videoPlaybackSessionId or "INVALID_SESSION_ID",
				universeId = item.universeId,
				rootPlaceId = item.placeId,
				gameSetTypeId = gameSortId,
				sortPos = sortPos,
				nativeAdData = item.adId,
				tileType = item.componentType,
				contentType = item.contentType,
				isMoment = if FFlagLuaAppDiscoveryMomentVideoTelemetry then v else nil,
			})
		end
	end, { pageContext, list, gameSortId, sortPos })

	local reportVideoEnd = React.useCallback(
		function(
			key: number?,
			endReason: string,
			videoPlaybackSessionId: string?,
			playbackTime: number,
			targetUniverseId: string?
		)
			if key ~= nil and list ~= nil then
				local item = list[key]
				if not item then
					mutedError("reportVideoEnd requires a valid entry")
				end
				local videoAssetId
				local v
				if FFlagLuaAppDiscoveryMomentVideoTelemetry then
					videoAssetId, v = getVideoAssetIdAndIsMoment(item, gameSortId) -- inferred equivalent call
				else
					videoAssetId = getVideoAssetId(item, gameSortId) -- inferred equivalent call
				end
				if not videoAssetId then
					mutedError("reportVideoEnd requires a valid videoAssetId")
				end

				discoveryVideoEndEvent(pageContext, {
					videoAssetId = videoAssetId,
					videoPlaybackSessionId = videoPlaybackSessionId or "INVALID_SESSION_ID",
					endReason = endReason,
					playbackTime = playbackTime,
					universeId = item.universeId,
					rootPlaceId = item.placeId,
					gameSetTypeId = gameSortId,
					sortPos = sortPos,
					targetUniverseId = targetUniverseId,
					nativeAdData = item.adId,
					tileType = item.componentType,
					contentType = item.contentType,
					isMoment = if FFlagLuaAppDiscoveryMomentVideoTelemetry then v else nil,
				})
			end
		end,
		{ pageContext, list, gameSortId, sortPos }
	)
	return (React.useMemo(function()
		return {
			reportVideoPlay = reportVideoPlay,
			reportVideoLoad = reportVideoLoad,
			reportVideoLoop = reportVideoLoop,
			reportVideoEnd = reportVideoEnd,
		}
	end, { reportVideoPlay, reportVideoLoad, reportVideoLoop, reportVideoEnd }))
end

return useVideoAnalytics