local HttpService = game:GetService("HttpService")
local TelemetryService = game:GetService("TelemetryService")
local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent
local Cryo = require(parent.Cryo)
local getPlatformTarget = require(parent.Analytics).getPlatformTarget
local t = require(parent.t)
local AppPage = require(parent.RobloxAppEnums).AppPage
local ContentType = require(parent.UnifiedLogging).ContentType
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local FFlagLuaAppGameImpressionsMobileAdsId = require(parent.SharedFlags).FFlagLuaAppGameImpressionsMobileAdsId
local FFlagTraversalHistoryDiscoveryTelemetry = require(parent.SharedFlags).FFlagTraversalHistoryDiscoveryTelemetry

local FFlagLuaAppMigrateGameEventsTelemetryService = require(parent.SharedFlags).FFlagLuaAppMigrateGameEventsTelemetryService

local FFlagLuaAppGameEventsTelemetryServiceShadowTraffic = require(parent.SharedFlags).FFlagLuaAppGameEventsTelemetryServiceShadowTraffic

local throttlingPercentage = game:DefineFastInt("LuaAppGameImpressionsEventThrottlingHundredthsPercent", 10000)

local throttlingPercentage2 = game:DefineFastInt("LuaAppGameImpressionsShadowThrottlingHundredthsPercent", 10000)

local FFlagLuaAppGameImpressionsAddUnifiedFields = require(parent.SharedFlags).FFlagLuaAppGameImpressionsAddUnifiedFields
local FFlagLuaAppSduiLandingPageEnabled = require(parent.SharedFlags).FFlagLuaAppSduiLandingPageEnabled
local FFlagLuaAppSduiFullTakeoverEnabled = require(parent.SharedFlags).FFlagLuaAppSduiFullTakeoverEnabled
local FFlagAppIaHomeCampaignSubTab = require(parent.SharedFlags).FFlagAppIaHomeCampaignSubTab
local FFlagBuildInspirationTab = require(parent.SharedFlags).FFlagBuildInspirationTab

local FFlagLuaAppAddAnalyticsDataToSeeAllImpressions = require(parent.SharedFlags).FFlagLuaAppAddAnalyticsDataToSeeAllImpressions
local FFlagSduiSearchResultsPageEnabled = require(parent.SharedFlags).FFlagSduiSearchResultsPageEnabled
local FFlagLuaAppSduiSearchResultsVideoPreview = require(parent.SharedFlags).FFlagLuaAppSduiSearchResultsVideoPreview
local FFlagLuaAppDiscoveryMomentVideoTelemetry = require(parent.SharedFlags).FFlagLuaAppDiscoveryMomentVideoTelemetry
local FFlagUserLibrary = require(parent.SharedFlags).FFlagUserLibrary

local v
if FFlagLuaAppMigrateGameEventsTelemetryService then
	v = {
		eventName = "gameImpressions",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 26, 2, 4 },
		description = "Fires when game tiles become visible to the user",
	}
end

local v2
if FFlagLuaAppGameEventsTelemetryServiceShadowTraffic then
	v2 = {
		eventName = "gameImpressionsShadow",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage2,
		lastUpdated = { 26, 3, 4 },
		description = "Shadow traffic for gameImpressions event recovery percentage",
	}
end

local strictInterface = t.strictInterface({
	absPositions = t.string,
	topicDataPositions = t.string,
	rootPlaceIds = t.string,
	universeIds = t.string,
	gameSetTypeId = t.string,
	sortPos = t.number,
	locale = t.string,

	thumbnailAssetIds = t.optional(t.string),
	thumbnailListIds = t.optional(t.string),
	videoThumbnailAssetIds = t.optional(t.string),
	videoIsMoment_arr = if FFlagLuaAppDiscoveryMomentVideoTelemetry then t.optional(t.string) else nil,
	componentType = t.optional(t.string),
	gameSetTargetId = t.optional(t.number),
	pageId = t.optional(t.string),
	adFlags = t.optional(t.string),
	adIds = t.optional(t.string),
	rows = t.optional(t.string),
	rowsOnPage = t.optional(t.string),
	positionsInRows = t.optional(t.string),
	tileBadgeContexts = t.optional(t.string),
	appliedFilters = t.optional(t.string),
	mobileAdvertisingId = if FFlagLuaAppGameImpressionsMobileAdsId then t.optional(t.string) else nil,
	footerTextLiterals = t.optional(t.string),
	footerLocalizationKeys = t.optional(t.string),
	loadSource = t.optional(t.string),
	tileTypes = t.optional(t.string),
	sortSubId = t.optional(t.string),
	analyticsData = t.optional(t.table),

	contentType = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.string) else nil,
	interactionUuid = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.string) else nil,
	hasSponsoredContent = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.boolean) else nil,
})

local deeplink = t.strictInterface({
	absPositions = t.string,
	topicDataPositions = t.string,
	rootPlaceIds = t.string,
	universeIds = t.string,
	gameSetTypeId = t.string,
	locale = t.string,
	seeAllFlag = t.number,

	gameSetTargetId = t.optional(t.number),
	pageId = t.optional(t.string),
	adFlags = t.optional(t.string),
	adIds = t.optional(t.string),
	thumbnailAssetIds = t.optional(t.string),
	thumbnailListIds = t.optional(t.string),
	videoThumbnailAssetIds = t.optional(t.string),
	videoIsMoment_arr = if FFlagLuaAppDiscoveryMomentVideoTelemetry then t.optional(t.string) else nil,
	tileBadgeContexts = t.optional(t.string),
	mobileAdvertisingId = if FFlagLuaAppGameImpressionsMobileAdsId then t.optional(t.string) else nil,
	appliedFilters = t.optional(t.string),
	footerTextLiterals = t.optional(t.string),
	footerLocalizationKeys = t.optional(t.string),
	tileTypes = t.optional(t.string),
	analyticsData = if FFlagLuaAppAddAnalyticsDataToSeeAllImpressions then t.optional(t.table) else nil,

	contentType = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.string) else nil,
	interactionUuid = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.string) else nil,
	hasSponsoredContent = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.boolean) else nil,
})

local strictInterface2 = t.strictInterface({
	absPositions = t.string,
	topicDataPositions = t.string,
	rootPlaceIds = t.string,
	universeIds = t.string,
	searchUuid = t.string,
	emphasisFlag = t.number,
	seeAllFlag = t.number,
	sortPos = t.optional(t.number),
	gameSetTypeId = t.optional(t.string),
	locale = t.optional(t.string),
	adFlags = t.optional(t.string),
	adIds = t.optional(t.string),
	rows = t.optional(t.string),
	rowsOnPage = t.optional(t.string),
	positionsInRows = t.optional(t.string),
	mobileAdvertisingId = if FFlagLuaAppGameImpressionsMobileAdsId then t.optional(t.string) else nil,
	thumbnailAssetIds = t.optional(t.string),
	thumbnailListIds = t.optional(t.string),
	videoThumbnailAssetIds = if FFlagLuaAppSduiSearchResultsVideoPreview then t.optional(t.string) else nil,
	videoIsMoment_arr = if FFlagLuaAppDiscoveryMomentVideoTelemetry then t.optional(t.string) else nil,
	footerTextLiterals = t.optional(t.string),
	footerLocalizationKeys = t.optional(t.string),
	tileBadgeContexts = t.optional(t.string),
	componentType = t.optional(t.string),
	tileTypes = t.optional(t.string),
	analyticsData = if FFlagSduiSearchResultsPageEnabled then t.optional(t.table) else nil,

	contentType = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.string) else nil,
	interactionUuid = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.string) else nil,
	hasSponsoredContent = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.boolean) else nil,
})

local recommended = t.strictInterface({
	absPositions = t.string,
	topicDataPositions = t.string,
	rootPlaceIds = t.string,
	universeIds = t.string,
	refId = t.string,
	adFlags = t.optional(t.string),
	adIds = t.optional(t.string),
	locale = t.optional(t.string),
	tileBadgeContexts = t.optional(t.string),
	mobileAdvertisingId = if FFlagLuaAppGameImpressionsMobileAdsId then t.optional(t.string) else nil,
	tileTypes = t.optional(t.string),

	contentType = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.string) else nil,
	interactionUuid = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.string) else nil,
	hasSponsoredContent = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.boolean) else nil,
})

local strictInterface3 = t.strictInterface({
	absPositions = t.string,
	topicDataPositions = t.string,
	rootPlaceIds = t.string,
	universeIds = t.string,
	sortPos = t.number,
	gameSetTypeId = t.optional(t.string),
	locale = t.optional(t.string),
	thumbnailAssetIds = t.optional(t.string),
	videoThumbnailAssetIds = t.optional(t.string),
	videoIsMoment_arr = if FFlagLuaAppDiscoveryMomentVideoTelemetry then t.optional(t.string) else nil,
	componentType = t.optional(t.string),
	rowsOnPage = t.optional(t.string),
	positionsInRows = t.optional(t.string),
	mobileAdvertisingId = if FFlagLuaAppGameImpressionsMobileAdsId then t.optional(t.string) else nil,

	gameSetTargetId = t.optional(t.number),
	adFlags = t.optional(t.string),
	adIds = t.optional(t.string),
	tileBadgeContexts = t.optional(t.string),
	thumbnailListIds = t.optional(t.string),
	tileTypes = t.optional(t.string),

	contentType = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.string) else nil,
	interactionUuid = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.string) else nil,
	hasSponsoredContent = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.boolean) else nil,
})

local inExpHistoryPage
if FFlagTraversalHistoryDiscoveryTelemetry then
	inExpHistoryPage = t.strictInterface({
		absPositions = t.string,
		positionsInRows = t.optional(t.string),
		rootPlaceIds = t.string,
		rows = t.string,
		rowsOnPage = t.string,
		topicDataPositions = t.string,
		universeIds = t.string,
		locale = t.optional(t.string),
		tileBadgeContexts = t.optional(t.string),

		contentType = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.string) else nil,
		interactionUuid = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.string) else nil,
		hasSponsoredContent = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.boolean) else nil,
	})
end

local strictInterface4 = t.strictInterface({
	universeIds = t.string,
	rootPlaceIds = t.string,
	absPositions = t.string,
	topicDataPositions = t.string,
	locale = t.string,

	gameSetTypeId = t.string,
	sortPos = t.number,

	tileTypes = t.optional(t.string),
	tileBadgeContexts = t.optional(t.string),
	componentType = t.optional(t.string),

	rows = t.optional(t.string),
	rowsOnPage = t.optional(t.string),
	positionsInRows = t.optional(t.string),

	analyticsData = t.optional(t.table),

	mobileAdvertisingId = if FFlagLuaAppGameImpressionsMobileAdsId then t.optional(t.string) else nil,
	hasSponsoredContent = if FFlagLuaAppGameImpressionsAddUnifiedFields then t.optional(t.boolean) else nil,
})

local byEventContext = {
	[AppPage.Home] = strictInterface,
	[AppPage.Games] = strictInterface,
	[AppPage.Campaign] = if FFlagAppIaHomeCampaignSubTab then strictInterface else nil,
	[AppPage.SduiLandingPage] = if FFlagLuaAppSduiLandingPageEnabled then strictInterface else nil,

	[AppPage.SduiFullTakeover] = if FFlagLuaAppSduiFullTakeoverEnabled then strictInterface else nil,

	[AppPage.UserLibrary] = if FFlagUserLibrary then strictInterface4 else nil,
	[AppPage.UserLibraryCollection] = if FFlagUserLibrary then strictInterface4 else nil,
	[AppPage.Build] = if FFlagBuildInspirationTab then strictInterface else nil,
	[AppPage.SearchPage] = strictInterface2,
	[AppPage.SearchLandingPage] = strictInterface3,
	recommended = recommended,
	Deeplink = deeplink,
	InExpHistoryPage = inExpHistoryPage,
}

return function(object, eventContext, customFields)
	local fn
	if customFields.seeAllFlag and (eventContext == AppPage.Home or eventContext == AppPage.Games) then
		fn = deeplink
	elseif FFlagAppIaHomeCampaignSubTab and customFields.seeAllFlag and eventContext == AppPage.Campaign then
		fn = deeplink
	else
		fn = byEventContext[eventContext]
	end

	if fn then
		local success, result = fn(customFields)

		if not success then
			DiscoveryEventErrorLogger.reportError("GameImpressionsEventInvalidInterface", result)
		end
	else
		DiscoveryEventErrorLogger.reportError(
			"GameImpressionsEventMissingInterface",
			`Missing interface for eventContext {eventContext} to type check gameImpressions event parameters`,
			{ eventContext = eventContext }
		)
	end

	if FFlagLuaAppGameImpressionsAddUnifiedFields then
		customFields = Cryo.Dictionary.join({
			interactionUuid = HttpService:GenerateGUID(false),
			contentType = ContentType.Game,
		}, customFields)
	end

	if customFields.analyticsData then
		local analyticsData = customFields.analyticsData
		customFields = Cryo.Dictionary.join(analyticsData, customFields, { analyticsData = Cryo.None })
	end

	if FFlagLuaAppMigrateGameEventsTelemetryService then
		TelemetryService:LogEvent(v, {
			eventContext = eventContext,
			standardizedFields = {
				Enum.TelemetryStandardizedField.AddSessionInfo,
				Enum.TelemetryStandardizedField.AddOsInfo,
			},
			customFields = customFields,
			legacyOverrideTargetForEventIngest = getPlatformTarget(),
		})
	else
		object:sendEventDeferred(eventContext, "gameImpressions", customFields)
	end

	if FFlagLuaAppGameEventsTelemetryServiceShadowTraffic then
		TelemetryService:LogEvent(v2, {
			eventContext = eventContext,
			standardizedFields = {
				Enum.TelemetryStandardizedField.AddSessionInfo,
				Enum.TelemetryStandardizedField.AddOsInfo,
			},
			customFields = customFields,
			legacyOverrideTargetForEventIngest = getPlatformTarget(),
		})
	end
end