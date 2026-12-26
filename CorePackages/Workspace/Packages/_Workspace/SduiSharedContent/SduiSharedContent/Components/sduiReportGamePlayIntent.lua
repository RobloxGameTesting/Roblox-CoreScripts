local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent
local calculateRowPositionFields = require(parent.UnifiedLogging).calculateRowPositionFields

local RobloxAppSessionization = require(parent.RobloxAppSessionization)
local SetGamePlaySession = RobloxAppSessionization.SetGamePlaySession

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local gamePlayIntent = DiscoveryAnalytics.Events.gamePlayIntent
local sponsoredGamesRecordClick = DiscoveryAnalytics.Requests.sponsoredGamesRecordClick

local SduiCoreSystem = require(parent.SduiCoreSystem)
local findAnalyticsFieldInAncestors = SduiCoreSystem.findAnalyticsFieldInAncestors

local function sduiReportGamePlayIntent(data)
	local sduiContext = data.sduiContext
	local analyticsContext = data.analyticsContext
	local universeId = data.universeId
	local placeId = data.placeId
	local rootPlaceId = data.rootPlaceId or placeId
	local appliedFilters = data.appliedFilters
	local launchData = data.launchData

	local eventIngest = sduiContext.dependencies.eventIngest
	local sessionService = sduiContext.dependencies.sessionService

	local collectionPosition
	local collectionId
	local itemsPerRow
	local startRowNumber
	local collectionData = analyticsContext.getCollectionData and analyticsContext.getCollectionData() or nil
	if collectionData then
		collectionPosition = collectionData.collectionPosition
		collectionId = collectionData.collectionId
		itemsPerRow = collectionData.itemsPerRow
		startRowNumber = collectionData.startRowNumber
	end
	local v = collectionPosition or findAnalyticsFieldInAncestors("collectionIndex", analyticsContext)
	local v2 = collectionId or findAnalyticsFieldInAncestors("collectionId", analyticsContext)
	local analyticsFieldInAncestors = findAnalyticsFieldInAncestors("gameSetTargetId", analyticsContext)

	local analyticsFieldInAncestors2 = findAnalyticsFieldInAncestors("itemPosition", analyticsContext, -1)
	local analyticsFieldInAncestors3 = findAnalyticsFieldInAncestors(
		"topicDataPosition",
		analyticsContext,
		analyticsFieldInAncestors2
	)

	local analyticsFieldInAncestors4 = findAnalyticsFieldInAncestors("heroUnitId", analyticsContext)

	local analyticsFieldInAncestors5 = findAnalyticsFieldInAncestors("eventContext", analyticsContext, "ExperienceTile")
	local analyticsFieldInAncestors6 = findAnalyticsFieldInAncestors("referralSource", analyticsContext)

	local analyticsFieldInAncestors7 = findAnalyticsFieldInAncestors("gamePlaySessionType", analyticsContext)
	if analyticsFieldInAncestors7 then
		SetGamePlaySession(sessionService, analyticsFieldInAncestors7, true)
	end

	local analyticsFieldInAncestors8 = findAnalyticsFieldInAncestors("nativeAdData", analyticsContext)
	if analyticsFieldInAncestors8 == nil then
		analyticsFieldInAncestors8 = findAnalyticsFieldInAncestors("adId", analyticsContext)
	end
	if analyticsFieldInAncestors8 then
		sponsoredGamesRecordClick(sduiContext.dependencies.networking, tostring(analyticsFieldInAncestors8))
	end

	local rowPositionFields
	if
		typeof(analyticsFieldInAncestors2) == "number"
		and typeof(itemsPerRow) == "number"
		and typeof(startRowNumber) == "number"
		and analyticsFieldInAncestors2 ~= -1
		and itemsPerRow ~= -1
		and startRowNumber ~= -1
	then
		rowPositionFields = calculateRowPositionFields(analyticsFieldInAncestors2, itemsPerRow, startRowNumber)
	else
		rowPositionFields = {}
	end

	local analyticsFieldInAncestors9 = findAnalyticsFieldInAncestors("tileType", analyticsContext, "GameTile")

	gamePlayIntent(eventIngest, tostring(analyticsFieldInAncestors5), {
		placeId = tostring(placeId or rootPlaceId),
		rootPlaceId = tonumber(rootPlaceId),
		universeId = tostring(universeId),
		sortIndex = if v then tostring(v) else nil,
		sortEntryIndex = if typeof(analyticsFieldInAncestors2) == "number" and analyticsFieldInAncestors2 ~= -1
			then tostring(analyticsFieldInAncestors2)
			else nil,

		referralSource = analyticsFieldInAncestors6,
		gameSetTypeId = if v2 then tostring(v2) else nil,
		gameSetTargetId = analyticsFieldInAncestors,
		appliedFilters = appliedFilters,
		topicDataPosition = typeof(analyticsFieldInAncestors3) == "number"
			and analyticsFieldInAncestors3 ~= -1
			and analyticsFieldInAncestors3
			or nil,

		nativeAdData = analyticsFieldInAncestors8,
		pageName = sduiContext.appPage,
		positionInRow = rowPositionFields.positionInRow,
		rowNumber = rowPositionFields.rowInSort,
		feedRowNumber = rowPositionFields.rowOnPage,
		heroUnitId = analyticsFieldInAncestors4,
		tileType = analyticsFieldInAncestors9,
		launchData = launchData,
		actionType = data.actionType,
	})
end

return sduiReportGamePlayIntent