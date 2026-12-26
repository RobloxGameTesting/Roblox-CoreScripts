local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local Cryo = require(parent.Cryo)
local Responsive = require(parent.Responsive)
local GetInputModeStore = Responsive.GetInputModeStore

local AppPage = require(parent.RobloxAppEnums).AppPage
local OpenGameDetails = require(parent.GameDetail).OpenGameDetails
local IntervalPerformanceTracker = require(parent.IntervalPerformanceTracker).IntervalPerformanceTracker
local sponsoredGamesRecordClick = require(parent.DiscoveryAnalytics).Requests.sponsoredGamesRecordClick
local calculateRowPositionFields = require(parent.UnifiedLogging).calculateRowPositionFields

local SduiCoreSystem = require(parent.SduiCoreSystem)
local findAnalyticsFieldInAncestors = SduiCoreSystem.findAnalyticsFieldInAncestors
local SduiParsers = SduiCoreSystem.SduiParsers
local SduiErrors = SduiCoreSystem.SduiErrors
local filterAndStringifyAnalyticsData = require(ServerDrivenUi.Analytics.filterAndStringifyAnalyticsData)

local FFlagEnableExperienceDetailsBottomSheet = require(parent.SharedFlags).FFlagEnableExperienceDetailsBottomSheet
local FFlagLuaAppEdpBottomSheetPeekViewEvents = require(parent.SharedFlags).FFlagLuaAppEdpBottomSheetPeekViewEvents
local FFlagLuaAppSduiPassSortSubId = require(parent.SharedFlags).FFlagLuaAppSduiPassSortSubId
local FFlagSduiFixSearchTelemetry = require(parent.SharedFlags).FFlagSduiFixSearchTelemetry
local FFlagLuaAppSduiSponsoredTwoByOneTile = require(parent.SharedFlags).FFlagLuaAppSduiSponsoredTwoByOneTile
local FFlagSduiForwardAnalyticsDataToGameClick = require(parent.SharedFlags).FFlagSduiForwardAnalyticsDataToGameClick

local v = {}

local function SduiOpenGameDetailsAction(p, data, p2)
	p2.dependencies.logger.reportCounter(
		SduiErrors.SduiCounterName.OpenGameDetailsAction,
		{
			name = GetInputModeStore(false).getLastInputType(false),
		},
		true
	)

	local actionParams = p and p.actionParams or v
	local analyticsFieldInAncestors = findAnalyticsFieldInAncestors("itemComponentType", data)
	if analyticsFieldInAncestors == "Tile" or analyticsFieldInAncestors == "GameTile" then
		IntervalPerformanceTracker:startTracking("AppGameTile_to_GameDetail", 2)
	end

	local placeId = actionParams.placeId or findAnalyticsFieldInAncestors("placeId", data)
	local universeId = actionParams.universeId or findAnalyticsFieldInAncestors("universeId", data)
	local analyticsFieldInAncestors2 = findAnalyticsFieldInAncestors("itemPosition", data)

	local analyticsFieldInAncestors3
	if FFlagSduiFixSearchTelemetry then
		analyticsFieldInAncestors3 = findAnalyticsFieldInAncestors(
			"topicDataPosition",
			data,
			analyticsFieldInAncestors2
		)
	else
		analyticsFieldInAncestors3 = analyticsFieldInAncestors2
	end

	local safeParseBoolean = SduiParsers.safeParseBoolean(
		findAnalyticsFieldInAncestors("adFlag", data, false),
		p2,
		data
	)

	local analyticsFieldInAncestors4 = findAnalyticsFieldInAncestors("nativeAdData", data)
	if analyticsFieldInAncestors4 == nil then
		analyticsFieldInAncestors4 = findAnalyticsFieldInAncestors("adId", data)
	end
	local placeIdOverride
	local joined
	local analyticsFieldInAncestors5
	if FFlagLuaAppSduiSponsoredTwoByOneTile then
		placeIdOverride = actionParams.placeIdOverride
		analyticsFieldInAncestors5 = findAnalyticsFieldInAncestors("tileType", data)

		joined = Cryo.Dictionary.join(actionParams.experienceJoinData or v, {
			nativeAdData = analyticsFieldInAncestors4,
			tileType = analyticsFieldInAncestors5,
		})
	end

	local analyticsFieldInAncestors6 = findAnalyticsFieldInAncestors("navigationUniverseId", data, universeId)

	local collectionPosition
	local collectionId
	local totalNumberOfItems
	local itemsPerRow
	local startRowNumber
	local collectionData = data.getCollectionData and data.getCollectionData() or nil
	if collectionData then
		collectionPosition = collectionData.collectionPosition
		collectionId = collectionData.collectionId
		totalNumberOfItems = collectionData.totalNumberOfItems
		itemsPerRow = collectionData.itemsPerRow
		startRowNumber = collectionData.startRowNumber
	end

	local v2 = collectionPosition or findAnalyticsFieldInAncestors("collectionIndex", data)
	local v3 = collectionId or findAnalyticsFieldInAncestors("collectionId", data)
	local v4 = totalNumberOfItems or findAnalyticsFieldInAncestors("totalNumberOfItems", data)
	local analyticsFieldInAncestors7 = findAnalyticsFieldInAncestors("gameSetTargetId", data)
	local analyticsFieldInAncestors8 = findAnalyticsFieldInAncestors("heroUnitId", data)
	local analyticsFieldInAncestors9 = tonumber(findAnalyticsFieldInAncestors("seeAllFlag", data)) or 0

	local dependencies = p2.dependencies
	if safeParseBoolean and analyticsFieldInAncestors4 then
		sponsoredGamesRecordClick(dependencies.networking, tostring(analyticsFieldInAncestors4))
	end

	local rowPositionFields = calculateRowPositionFields(analyticsFieldInAncestors2, itemsPerRow, startRowNumber)

	local analyticsFieldInAncestors10 = findAnalyticsFieldInAncestors("appliedFilters", data)

	local analyticsFieldInAncestors11
	if FFlagLuaAppSduiPassSortSubId then
		analyticsFieldInAncestors11 = findAnalyticsFieldInAncestors("sortSubId", data)
	end

	local v5
	if FFlagSduiForwardAnalyticsDataToGameClick then
		v5 = filterAndStringifyAnalyticsData(
			Cryo.Dictionary.join(
				collectionData or v,
				data.ancestorAnalyticsData or v,
				data.analyticsData or v
			)
		)
	end

	local inheritReferralSession = actionParams.inheritReferralSession == true

	if inheritReferralSession then
		local analyticsFieldInAncestors12 = findAnalyticsFieldInAncestors("hostUniverseId", data)
		dependencies.gameAnalytics.reportOpenGameDetailFromGameDetail(
			if FFlagLuaAppSduiSponsoredTwoByOneTile and placeIdOverride then placeIdOverride else placeId,
			analyticsFieldInAncestors2,
			v4,
			safeParseBoolean,
			analyticsFieldInAncestors4,
			tostring(universeId),
			p2.appPage,
			analyticsFieldInAncestors12
		)
	else
		dependencies.gameAnalytics.reportOpenGameDetailWithId(
			if FFlagLuaAppSduiSponsoredTwoByOneTile and placeIdOverride then placeIdOverride else placeId,
			tostring(v3),
			analyticsFieldInAncestors7,
			v2,
			analyticsFieldInAncestors2,
			v4,
			safeParseBoolean,
			analyticsFieldInAncestors4,
			tostring(universeId),
			p2.appPage,
			tostring(analyticsFieldInAncestors6),
			analyticsFieldInAncestors10,
			analyticsFieldInAncestors3,
			true,
			rowPositionFields.positionInRow,
			rowPositionFields.rowInSort,
			rowPositionFields.rowOnPage,
			analyticsFieldInAncestors8,
			nil,
			if FFlagLuaAppSduiSponsoredTwoByOneTile and analyticsFieldInAncestors5 then analyticsFieldInAncestors5 else nil,
			if FFlagLuaAppSduiPassSortSubId and analyticsFieldInAncestors11 then tostring(analyticsFieldInAncestors11) else nil,
			if FFlagSduiForwardAnalyticsDataToGameClick then v5 else nil,
			analyticsFieldInAncestors9
		)
	end

	local navigation = dependencies.getNavigation()
	dependencies.dispatch(OpenGameDetails(
		tostring(analyticsFieldInAncestors6),
		navigation,
		{
			index = analyticsFieldInAncestors2,
			placeIdOverride = if FFlagLuaAppSduiSponsoredTwoByOneTile and placeIdOverride then placeIdOverride else nil,
			experienceJoinData = if FFlagLuaAppSduiSponsoredTwoByOneTile and joined then joined else nil,

			mountAsFullView = if FFlagLuaAppEdpBottomSheetPeekViewEvents then nil
				elseif FFlagEnableExperienceDetailsBottomSheet then p2.appPage == AppPage.GameDetail
				else nil,
		},
		dependencies.networking
	))
	p2.dependencies.logger.reportCounter(
		SduiErrors.SduiCounterName.OpenGameDetailsActionFinish,
		{
			name = GetInputModeStore(false).getLastInputType(false),
		},
		true
	)
end

return SduiOpenGameDetailsAction