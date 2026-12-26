local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local discoveryVideoEndEvent = DiscoveryAnalytics.Events.discoveryVideoEndEvent
local discoveryVideoLoadEvent = DiscoveryAnalytics.Events.discoveryVideoLoadEvent
local discoveryVideoLoopEvent = DiscoveryAnalytics.Events.discoveryVideoLoopEvent
local discoveryVideoPlayEvent = DiscoveryAnalytics.Events.discoveryVideoPlayEvent

local DiscoveryUtils = require(parent.DiscoveryUtils)
local DiscoveryEventErrorLogger = DiscoveryUtils.DiscoveryEventErrorLogger
local parseBooleanString = DiscoveryUtils.parseBooleanString

local SduiCoreSystem = require(parent.SduiCoreSystem)
local findAnalyticsFieldInAncestors = SduiCoreSystem.findAnalyticsFieldInAncestors

local VideoUtils = require(parent.VideoUtils)
local VideoActions = VideoUtils.AnalyticsEnums.VideoActions
local VideoLogger = VideoUtils.VideoLogger

local FFlagLuaAppDiscoveryMomentVideoTelemetry = require(parent.SharedFlags).FFlagLuaAppDiscoveryMomentVideoTelemetry

local function asOptionalString(value): string? -- 5 equivalent calls inferred from this helper
	return if value ~= nil then tostring(value) else nil
end

local function asOptionalBoolean(analyticsFieldInAncestors) -- 1 equivalent call inferred from this helper
	if type(analyticsFieldInAncestors) == "boolean" then
		return analyticsFieldInAncestors
	end
	return if type(analyticsFieldInAncestors) == "string" then parseBooleanString(analyticsFieldInAncestors) else nil
end

local function reportMissingVideoAssetId(actionType: string, pageContext: string, universeId: string?, placeId: string?) -- 4 equivalent calls inferred from this helper
	DiscoveryEventErrorLogger.reportError(
		"UnifiedVideoEngagementEvent_MissingVideoAssetId",
		`SDUI video analytics "{actionType}" is missing videoAssetId on page "{pageContext}"`,
		{
			actionType = actionType,
			pageContext = pageContext,
			universeId = universeId,
			placeId = placeId,
		}
	)
end

local function useSduiVideoAnalytics(p, pageContext: string, data)
	local callback = React.useCallback(function(videoPlaybackSessionId: string?)
		local collectionData = if p.getCollectionData then p.getCollectionData() else nil
		local videoAssetId = asOptionalString(findAnalyticsFieldInAncestors("videoAssetId", p)) -- inferred equivalent call
		local analyticsFieldInAncestors = findAnalyticsFieldInAncestors("nativeAdData", p)
			or findAnalyticsFieldInAncestors("adId", p)

		return {
			videoAssetId = videoAssetId,
			videoPlaybackSessionId = videoPlaybackSessionId or "INVALID_SESSION_ID",
			universeId = data.universeId,
			rootPlaceId = data.placeId,
			gameSetTypeId = if collectionData then asOptionalString(collectionData.collectionId) else nil, -- inferred equivalent call
			sortPos = if collectionData then collectionData.collectionPosition else nil,
			nativeAdData = asOptionalString(analyticsFieldInAncestors), -- inferred equivalent call
			tileType = asOptionalString(findAnalyticsFieldInAncestors("tileType", p)), -- inferred equivalent call
			contentType = asOptionalString(findAnalyticsFieldInAncestors("contentType", p)), -- inferred equivalent call
			isMoment = if FFlagLuaAppDiscoveryMomentVideoTelemetry
				then asOptionalBoolean(findAnalyticsFieldInAncestors("isMoment", p)) -- inferred equivalent call
				else nil,
		}
	end, { p, data.universeId, data.placeId })

	local reportVideoPlay = React.useCallback(function(_: number?, p: string?)
		local result = callback(p)
		if not result.videoAssetId then
			reportMissingVideoAssetId("play", pageContext, data.universeId, data.placeId) -- inferred equivalent call
		end
		discoveryVideoPlayEvent(pageContext, result)
	end, { callback, pageContext, data.universeId, data.placeId })

	local reportVideoLoad = React.useCallback(
		function(_: number?, p: string?, totalDuration: number, loadTime: number)
			local result = callback(p)
			if not result.videoAssetId then
				reportMissingVideoAssetId("load", pageContext, data.universeId, data.placeId) -- inferred equivalent call
			end

			discoveryVideoLoadEvent(pageContext, {
				videoAssetId = result.videoAssetId,
				videoPlaybackSessionId = result.videoPlaybackSessionId,
				totalDuration = totalDuration,
				loadTime = loadTime,
				universeId = result.universeId,
				rootPlaceId = result.rootPlaceId,
				gameSetTypeId = result.gameSetTypeId,
				sortPos = result.sortPos,
				nativeAdData = result.nativeAdData,
				tileType = result.tileType,
				contentType = result.contentType,
				isMoment = if FFlagLuaAppDiscoveryMomentVideoTelemetry then result.isMoment else nil,
			})
			if result.videoAssetId and data.sourceId then
				VideoLogger.reportVideoAction(VideoActions.load, pageContext, {
					videoAssetId = result.videoAssetId,
					source = data.source,
					sourceId = data.sourceId,
					playbackSessionId = result.videoPlaybackSessionId,
				}, { loadTime = loadTime })
			end
		end,
		{
			callback,
			pageContext,
			data.source,
			data.sourceId,
			data.universeId,
			data.placeId,
		}
	)

	local reportVideoLoop = React.useCallback(function(_: number?, p: string?)
		local result = callback(p)
		if not result.videoAssetId then
			reportMissingVideoAssetId("loop", pageContext, data.universeId, data.placeId) -- inferred equivalent call
		end
		discoveryVideoLoopEvent(pageContext, result)
	end, { callback, pageContext, data.universeId, data.placeId })

	local reportVideoEnd = React.useCallback(
		function(_: number?, endReason: string, p: string?, playbackTime: number, targetUniverseId: string?)
			local result = callback(p)
			if not result.videoAssetId then
				reportMissingVideoAssetId("end", pageContext, data.universeId, data.placeId) -- inferred equivalent call
			end

			discoveryVideoEndEvent(pageContext, {
				videoAssetId = result.videoAssetId,
				videoPlaybackSessionId = result.videoPlaybackSessionId,
				endReason = endReason,
				playbackTime = playbackTime,
				universeId = result.universeId,
				rootPlaceId = result.rootPlaceId,
				gameSetTypeId = result.gameSetTypeId,
				sortPos = result.sortPos,
				targetUniverseId = targetUniverseId,
				nativeAdData = result.nativeAdData,
				tileType = result.tileType,
				contentType = result.contentType,
				isMoment = if FFlagLuaAppDiscoveryMomentVideoTelemetry then result.isMoment else nil,
			})
		end,
		{ callback, pageContext, data.universeId, data.placeId }
	)

	return React.useMemo(function()
		return {
			reportVideoPlay = reportVideoPlay,
			reportVideoLoad = reportVideoLoad,
			reportVideoLoop = reportVideoLoop,
			reportVideoMute = nil,
			reportVideoEnd = reportVideoEnd,
		}
	end, { reportVideoPlay, reportVideoLoad, reportVideoLoop, reportVideoEnd })
end

return useSduiVideoAnalytics