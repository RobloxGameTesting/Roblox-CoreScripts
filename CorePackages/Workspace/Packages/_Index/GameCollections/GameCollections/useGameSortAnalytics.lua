local GameCollections = script:FindFirstAncestor("GameCollections")

local parent = GameCollections.Parent
local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useRoactService = RobloxAppHooks.useRoactService
local AppPage = require(parent.RobloxAppEnums).AppPage
local RoactAnalyticsCommonGameEvents = require(parent.RoactServiceTags).RoactAnalyticsCommonGameEvents
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local gamePlayIntent = require(parent.DiscoveryAnalytics).Events.gamePlayIntent
local reportGameAttributionError = require(parent.DiscoveryAnalytics).Events.reportGameAttributionError
local mutedError = require(parent.Loggers).mutedError
local RoactUtils = require(parent.RoactUtils)
local useStore = RoactUtils.Hooks.RoactRodux.useStore
local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameCollectionItemTypes = DiscoveryTypes.GameCollectionItemTypes
local DiscoveryAvailability = require(parent.DiscoveryAvailability)
local GameSortLoadSource = DiscoveryAvailability.GameSortLoadSource
local feedScroll = require(parent.ScrollTelemetry).feedScroll
local calculateRowPositionFields = require(parent.UnifiedLogging).calculateRowPositionFields
local Cryo = require(parent.Cryo)

local FFlagLuaAppLogGameAttributionError = require(parent.SharedFlags).FFlagLuaAppLogGameAttributionError
local FFlagLuaAppGameDetailsAttributionFix = require(parent.SharedFlags).FFlagLuaAppGameDetailsAttributionFix

local v = {}

local function mergeAnalyticsData(analyticsData, analyticsData2) -- 2 equivalent calls inferred from this helper
	if not analyticsData and not analyticsData2 then
		return nil
	end
	local joined = Cryo.Dictionary.join(analyticsData or v, analyticsData2 or v)
	return if next(joined) then joined else nil
end

local v2 = if FFlagLuaAppLogGameAttributionError
	then {
		GameDetail = "GameDetail",
		PlayIntent = "PlayIntent",
	}
	else nil

local function getGameSetTypeId(data, flag: boolean, isSearchPage: boolean?) -- 1 equivalent call inferred from this helper
	if data ~= nil then
		if flag or isSearchPage then
			return data.topicId
		end
		return data.gameSetTypeId
	end

	return nil
end

local function getGameSetTargetId(data, flag: boolean) -- 1 equivalent call inferred from this helper
	if not flag and data ~= nil then
		return data.gameSetTargetId
	end

	return nil
end

local function getAppliedFilters(data, flag: boolean) -- 1 equivalent call inferred from this helper
	if not flag and data then
		return data.appliedFilters
	end

	return nil
end

local function useGameSortAnalytics(data, flag: boolean, p: number, pageName: string, p2, list, p3: number, p4: number?)
	local store = useStore()
	local roactService = useRoactService(RoactAnalyticsCommonGameEvents)
	local roactService2 = useRoactService(AppEventIngestService)

	local gameSetTypeId = getGameSetTypeId(data, flag, pageName == AppPage.SearchPage) -- inferred equivalent call
	local gameSetTargetId = getGameSetTargetId(data, flag) -- inferred equivalent call
	local appliedFilters = getAppliedFilters(data, flag) -- inferred equivalent call
	local sortLoadSource = if pageName == AppPage.Home and data and data.topicId
		then GameSortLoadSource.getSortLoadSource(data.topicId)
		else nil

	local sortSubId = if data then data.sortSubId else nil
	local analyticsData = if data then data.analyticsData else nil

	local callback = React.useCallback(
		function(sortEntryIndex: number?, clickedUniverseId: string?)
			if FFlagLuaAppGameDetailsAttributionFix then
				local v
				local item

				if sortEntryIndex and list then
					item = list[sortEntryIndex]
					v = not item or item.universeId ~= clickedUniverseId
				else
					v = true
				end

				if v then
					reportGameAttributionError(pageName, {
						errorType = v2.GameDetail,
						clickedUniverseId = clickedUniverseId,
						universeId = if item then item.universeId else nil,
						gameSetTypeId = gameSetTypeId,
						gameSetTargetId = gameSetTargetId,
						sortIndex = p,
						sortEntryIndex = sortEntryIndex or nil,
					})
				end
			end

			if sortEntryIndex ~= nil and list ~= nil then
				local item = list[sortEntryIndex]
				if not item then
					mutedError("reportGameDetailOpened requires a valid entry")
				end

				local rowPositionFields = calculateRowPositionFields(sortEntryIndex, p3, p4)

				local mergedAnalyticsData = mergeAnalyticsData(analyticsData, item.analyticsData) -- inferred equivalent call

				roactService.reportOpenGameDetailWithId(
					item.placeIdOverride or item.placeId,
					gameSetTypeId,
					gameSetTargetId,
					p,
					sortEntryIndex,
					#list,
					item.isSponsored,
					item.adId,
					item.universeId,
					pageName,
					clickedUniverseId,
					appliedFilters,
					item.topicContentsIndex or sortEntryIndex,
					nil,
					rowPositionFields.positionInRow,
					rowPositionFields.rowInSort,
					rowPositionFields.rowOnPage,
					nil,
					sortLoadSource,
					item.tileType or GameCollectionItemTypes.GameCollectionItemType.GameTile,
					sortSubId,
					mergedAnalyticsData
				)
			end
		end,
		{
			roactService,
			p,
			pageName,
			gameSetTypeId,
			gameSetTargetId,
			list,
			p3,
			p4,
			sortLoadSource,
			sortSubId,
			analyticsData,
		}
	)

	local callback2 = React.useCallback(
		function(data, referralSource: string?, _: string?, p5: string, sortEntryIndex: number?, actionType: string?)
			if FFlagLuaAppLogGameAttributionError then
				local v
				local item

				if sortEntryIndex and list then
					item = list[sortEntryIndex]
					v = not item or item.universeId ~= data.universeId
				else
					v = true
				end

				if v then
					reportGameAttributionError(p5, {
						errorType = v2.PlayIntent,
						clickedUniverseId = data.universeId,
						universeId = if item then item.universeId else nil,
						gameSetTypeId = gameSetTypeId,
						gameSetTargetId = gameSetTargetId,
						sortIndex = p,
						sortEntryIndex = sortEntryIndex or nil,
					})
				end
			end

			local rowPositionFields = calculateRowPositionFields(sortEntryIndex, p3, p4)

			local analyticsData2 = mergeAnalyticsData(analyticsData, data.analyticsData) -- inferred equivalent call

			gamePlayIntent(roactService2, p5, {
				placeId = data.placeIdOverride or data.placeId,
				rootPlaceId = tonumber(data.placeId),
				universeId = data.universeId,
				sortIndex = tostring(p),
				sortEntryIndex = if sortEntryIndex then tostring(sortEntryIndex) else nil,
				referralSource = referralSource,
				gameSetTypeId = gameSetTypeId,
				gameSetTargetId = gameSetTargetId,
				appliedFilters = appliedFilters,
				topicDataPosition = data.topicContentsIndex or sortEntryIndex,
				nativeAdData = data.adId,
				pageName = pageName,
				positionInRow = rowPositionFields.positionInRow,
				rowNumber = rowPositionFields.rowInSort,
				feedRowNumber = rowPositionFields.rowOnPage,
				loadSource = sortLoadSource,
				launchData = data.launchDataOverride,
				sortSubId = sortSubId,
				tileType = data.tileType or GameCollectionItemTypes.GameCollectionItemType.GameTile,
				analyticsData = analyticsData2,
				actionType = actionType,
			})
		end,
		{
			p,
			roactService2,
			gameSetTypeId,
			gameSetTargetId,
			if FFlagLuaAppLogGameAttributionError then list else nil,
			pageName,
			p3,
			p4,
			sortLoadSource,
			sortSubId,
			analyticsData,
		}
	)

	local callback3 = React.useCallback(
		function()
			roactService.reportSeeAllWithId(gameSetTypeId, gameSetTargetId, p)
		end,
		{
			roactService,
			gameSetTypeId,
			gameSetTargetId,
			p,
		}
	)

	local callback4 = React.useCallback(
		function(distance: number, scrollDuration: number, startPos: number)
			if p2 and p2.current ~= nil then
				local scrollingDirection = p2.current.ScrollingDirection
				local scrollAreaSize = 0
				if scrollingDirection == Enum.ScrollingDirection.X then
					scrollAreaSize = p2.current.AbsoluteSize.X
				elseif scrollingDirection == Enum.ScrollingDirection.Y then
					scrollAreaSize = p2.current.AbsoluteSize.Y
				else
					mutedError(`Direction {scrollingDirection.Name} is an unsupported option for feedScroll event`)
				end

				local screenSize = store:getState().ScreenSize
				local v = {
					distance = distance,
					screenSizeX = screenSize.X,
					screenSizeY = screenSize.Y,
					scrollAreaSize = scrollAreaSize,
					scrollDepth = if scrollAreaSize > 0 then distance / scrollAreaSize else nil,
					startDepth = if scrollAreaSize > 0 then startPos / scrollAreaSize else nil,
					startPos = startPos,
					scrollDuration = scrollDuration,
					sortPos = p,
					gameSetTypeId = gameSetTypeId,
					gameSetTargetId = gameSetTargetId,
				}
				feedScroll(roactService2, pageName, scrollingDirection, v)
			end
		end,
		{
			roactService2,
			p,
			pageName,
			p2,
			gameSetTypeId,
			gameSetTargetId,
			store,
		}
	)

	return callback, callback2, callback3, callback4
end

return useGameSortAnalytics