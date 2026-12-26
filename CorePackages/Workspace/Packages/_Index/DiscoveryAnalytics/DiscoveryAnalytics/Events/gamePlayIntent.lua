local HttpService = game:GetService("HttpService")
local AppStorageService = game:GetService("AppStorageService")
local TelemetryService = game:GetService("TelemetryService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent

local Cryo = require(parent.Cryo)
local getPlatformTarget = require(parent.Analytics).getPlatformTarget
local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local FFlagLuaAppGamePlayIntentEventMobileAdsId = require(parent.SharedFlags).FFlagLuaAppGamePlayIntentEventMobileAdsId
local FFlagTraversalHistoryDiscoveryTelemetry = require(parent.SharedFlags).FFlagTraversalHistoryDiscoveryTelemetry

local FFlagLuaAppMigrateGameEventsTelemetryService = require(parent.SharedFlags).FFlagLuaAppMigrateGameEventsTelemetryService

local FFlagLuaAppGameEventsTelemetryServiceShadowTraffic = require(parent.SharedFlags).FFlagLuaAppGameEventsTelemetryServiceShadowTraffic
local FFlagLuaAppContinueSortInstantPlay = require(parent.SharedFlags).FFlagLuaAppContinueSortInstantPlay

local FFlagEnableExperienceInviteCardJoinAnalytics = require(parent.SharedFlags).FFlagEnableExperienceInviteCardJoinAnalytics

local throttlingPercentage = game:DefineFastInt("LuaAppGamePlayIntentEventThrottlingHundredthsPercent", 10000)

local throttlingPercentage2 = game:DefineFastInt("LuaAppGamePlayIntentShadowThrottlingHundredthsPercent", 10000)

local Constants = require(DiscoveryAnalytics.Constants)

local v
if FFlagLuaAppMigrateGameEventsTelemetryService then
	v = {
		eventName = "gamePlayIntent",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 26, 2, 4 },
		description = "Fires when the user clicks on a Play Button",
	}
end

local v2
if FFlagLuaAppGameEventsTelemetryServiceShadowTraffic then
	v2 = {
		eventName = "gamePlayIntentShadow",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage2,
		lastUpdated = { 26, 3, 4 },
		description = "Shadow traffic for gamePlayIntent event recovery percentage",
	}
end

local playGameFromPlayTogether = t.strictInterface({
	placeId = t.union(t.string, t.number),
	rootPlaceId = t.union(t.number, t.string),
	referralSource = t.optional(t.string),
	sortIndex = t.optional(t.string),
	sortEntryIndex = t.optional(t.string),
	gameSetTypeId = t.optional(t.string),
	gameSetTargetId = t.optional(t.number),
	linkId = t.optional(t.union(t.string, t.number)),
	linkType = t.optional(t.string),
	linkStatus = t.optional(t.string),
	conversationId = t.optional(t.union(t.number, t.string)),
	joinAttemptId = t.optional(t.string),
	uid = t.optional(t.string),
	launchData = t.optional(t.string),
	pageName = t.optional(t.string),
})

local playButton = t.strictInterface({
	placeId = t.union(t.string, t.number),
	rootPlaceId = t.union(t.number, t.string),
	referralSource = t.optional(t.string),
	universeId = t.string,
	launchData = t.optional(t.string),
	tileType = t.optional(t.string),
	nativeAdData = t.optional(t.string),
	pageName = t.optional(t.string),
	actionType = t.optional(t.string),
})

local strictInterface = t.strictInterface({
	placeId = t.string,
	rootPlaceId = t.number,
	universeId = t.string,
	referralSource = t.optional(t.string),
	sortIndex = t.string,
	sortEntryIndex = t.string,
	gameSetTypeId = t.optional(t.string),
	gameSetTargetId = t.optional(t.number),
	appliedFilters = t.optional(t.string),
	topicDataPosition = t.optional(t.number),
	nativeAdData = t.optional(t.string),
	pageName = t.optional(t.string),
	positionInRow = t.optional(t.number),
	rowNumber = t.optional(t.number),
	feedRowNumber = t.optional(t.number),
	heroUnitId = t.optional(t.string),
	loadSource = t.optional(t.string),
	launchData = t.optional(t.string),
	sortSubId = t.optional(t.string),
	tileType = t.string,
	analyticsData = t.optional(t.table),
	actionType = t.optional(t.string),
})

local strictInterface2 = t.strictInterface({
	placeId = t.string,
	rootPlaceId = t.number,
	universeId = t.string,
	sortEntryIndex = t.string,
	gameSetTypeId = t.string,
	sortIndex = t.string,
	rowOnPage = t.optional(t.number),
	topicDataPosition = t.optional(t.number),
	nativeAdData = t.optional(t.string),
	pageName = t.optional(t.string),
	launchData = t.optional(t.string),
	tileType = t.string,
	positionInRow = t.optional(t.number),
	rowNumber = t.optional(t.number),
	feedRowNumber = t.optional(t.number),
	actionType = t.optional(t.string),
})

local strictInterface3 = t.strictInterface({
	placeId = t.string,
	rootPlaceId = t.number,
	joinAttemptId = t.optional(t.string),
	friendId = t.string,
	pageName = t.optional(t.string),
})

local strictInterface4 = t.strictInterface({
	placeId = t.string,
	rootPlaceId = t.number,
	joinAttemptId = t.optional(t.string),
	friendId = t.string,
	pageName = t.optional(t.string),
})

local playGameFromLinkCard = t.strictInterface({
	placeId = t.string,
	rootPlaceId = t.number,
	joinAttemptId = t.optional(t.string),
	conversationId = t.optional(t.string),
	pageName = t.optional(t.string),
})

local strictInterface5
if FFlagEnableExperienceInviteCardJoinAnalytics then
	strictInterface5 = t.strictInterface({
		placeId = t.string,
		rootPlaceId = t.number,
		universeId = t.string,
		joinAttemptId = t.optional(t.string),
		conversationId = t.optional(t.string),
	})
end

local shareLinks = t.strictInterface({
	placeId = t.union(t.string, t.number),
	rootPlaceId = t.union(t.number, t.string),
	linkId = t.string,
	linkType = t.string,
	linkStatus = t.string,
	joinAttemptId = t.optional(t.string),
	pageName = t.optional(t.string),
})

local strictInterface6 = t.strictInterface({
	friendId = t.string,
	pageName = t.string,
	placeId = t.optional(t.string),
	rootPlaceId = t.optional(t.string),
	joinAttemptId = t.string,
})

local strictInterface7 = t.strictInterface({
	placeId = t.string,
	rootPlaceId = t.number,
	universeId = t.string,
	referralSource = t.string,
	sortIndex = t.string,
	sortEntryIndex = t.string,
	gameSetTypeId = t.string,
	gameSetTargetId = t.optional(t.number),
	topicDataPosition = t.optional(t.number),
	nativeAdData = t.optional(t.string),
	pageName = t.optional(t.string),
	tileType = t.string,
	actionType = t.optional(t.string),
})

local strictInterface8
if FFlagTraversalHistoryDiscoveryTelemetry then
	strictInterface8 = t.strictInterface({
		placeId = t.string,
		universeId = t.string,
		sortEntryIndex = t.string,
		pageName = t.optional(t.string),
	})
end

local byEventContext = {
	PlayButton = playButton,
	[Constants.Context.ExperienceTile] = strictInterface,
	[Constants.Context.SearchExperienceTile] = strictInterface2,
	[Constants.Context.PeopleListInHomePage] = strictInterface3,
	[Constants.Context.GamePlayIntentInPlacesList] = strictInterface4,
	shareLinks = shareLinks,
	PlayGameFromPlayTogether = playGameFromPlayTogether,
	PlayGameFromLinkCard = playGameFromLinkCard,
	[Constants.Context.ChatInviteCard] = if FFlagEnableExperienceInviteCardJoinAnalytics then strictInterface5 else nil,

	[Constants.Context.PlayerContextualMenu] = strictInterface6,
	[Constants.Context.HoldToPlayLauncher] = strictInterface7,
	[Constants.Context.InExpHistoryTile] = if FFlagTraversalHistoryDiscoveryTelemetry then strictInterface8 else nil,

	[Constants.Context.InstantPlay] = if FFlagLuaAppContinueSortInstantPlay then strictInterface else nil,
}

local function addMobileAdvertisingIdToEventParams(state) -- 1 equivalent call inferred from this helper
	local mobileAdvertisingId = AppStorageService:GetItem("MobileAdvertisingId")
	if mobileAdvertisingId and mobileAdvertisingId ~= "" then
		state.mobileAdvertisingId = mobileAdvertisingId
	end
end

return function(object, eventContext: string, state)
	if byEventContext[eventContext] ~= nil then
		local fn = byEventContext[eventContext]
		local success, result = fn(state)

		if not success then
			DiscoveryEventErrorLogger.reportError("GamePlayIntentInvalidInterface", result)
		end
	else
		DiscoveryEventErrorLogger.reportError(
			"GamePlayIntentMissingInterface",
			`Missing interface for eventContext {eventContext} to type check gamePlayIntent event parameters`,
			{ eventContext = eventContext }
		)
	end

	local analyticsData = state.analyticsData

	if not state.interactionUuid then
		state.interactionUuid = HttpService:GenerateGUID(false)
	end

	if not state.contentType then
		state.contentType = "Game"
	end

	if not state.actionType then
		state.actionType = "PlayButtonClick"
	end

	if FFlagLuaAppGamePlayIntentEventMobileAdsId then
		addMobileAdvertisingIdToEventParams(state) -- inferred equivalent call
	end

	if FFlagLuaAppMigrateGameEventsTelemetryService then
		local customFields = {
			placeId = state.placeId,
			rootPlaceId = state.rootPlaceId,
			universeId = state.universeId,
			referralSource = state.referralSource,
			sortIndex = state.sortIndex,
			sortEntryIndex = state.sortEntryIndex,
			gameSetTypeId = state.gameSetTypeId,
			gameSetTargetId = state.gameSetTargetId,
			linkId = state.linkId,
			linkType = state.linkType,
			linkStatus = state.linkStatus,
			conversationId = state.conversationId,
			joinAttemptId = state.joinAttemptId,
			friendId = state.friendId,
			pageName = state.pageName,
			rowOnPage = state.rowOnPage,
			appliedFilters = state.appliedFilters,
			topicDataPosition = state.topicDataPosition,
			nativeAdData = state.nativeAdData,
			interactionUuid = state.interactionUuid,
			contentType = state.contentType,
			actionType = state.actionType,
			positionInRow = state.positionInRow,
			rowNumber = state.rowNumber,
			feedRowNumber = state.feedRowNumber,
			heroUnitId = state.heroUnitId,
			mobileAdvertisingId = if FFlagLuaAppGamePlayIntentEventMobileAdsId then state.mobileAdvertisingId else nil,

			loadSource = state.loadSource,
			launchData = if state.launchData then state.launchData else nil,
			sortSubId = state.sortSubId,
			tileType = state.tileType,
		}

		if analyticsData then
			customFields = Cryo.Dictionary.join(analyticsData, customFields)
		end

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
		local v3 = {
			placeId = state.placeId,
			rootPlaceId = state.rootPlaceId,
			universeId = state.universeId,
			referralSource = state.referralSource,
			sortIndex = state.sortIndex,
			sortEntryIndex = state.sortEntryIndex,
			gameSetTypeId = state.gameSetTypeId,
			gameSetTargetId = state.gameSetTargetId,
			linkId = state.linkId,
			linkType = state.linkType,
			linkStatus = state.linkStatus,
			conversationId = state.conversationId,
			joinAttemptId = state.joinAttemptId,
			friendId = state.friendId,
			pageName = state.pageName,
			rowOnPage = state.rowOnPage,
			appliedFilters = state.appliedFilters,
			topicDataPosition = state.topicDataPosition,
			nativeAdData = state.nativeAdData,
			interactionUuid = state.interactionUuid,
			contentType = state.contentType,
			actionType = state.actionType,
			positionInRow = state.positionInRow,
			rowNumber = state.rowNumber,
			feedRowNumber = state.feedRowNumber,
			heroUnitId = state.heroUnitId,
			mobileAdvertisingId = if FFlagLuaAppGamePlayIntentEventMobileAdsId then state.mobileAdvertisingId else nil,

			loadSource = state.loadSource,
			launchData = if state.launchData then state.launchData else nil,
			sortSubId = state.sortSubId,
			tileType = state.tileType,
		}

		if analyticsData then
			v3 = Cryo.Dictionary.join(analyticsData, v3)
		end

		object:sendEventDeferred(eventContext, "gamePlayIntent", v3)
	end

	if FFlagLuaAppGameEventsTelemetryServiceShadowTraffic then
		TelemetryService:LogEvent(v2, {
			eventContext = eventContext,
			standardizedFields = {
				Enum.TelemetryStandardizedField.AddSessionInfo,
				Enum.TelemetryStandardizedField.AddOsInfo,
			},
			customFields = {
				placeId = state.placeId,
				rootPlaceId = state.rootPlaceId,
				universeId = state.universeId,
				referralSource = state.referralSource,
				sortIndex = state.sortIndex,
				sortEntryIndex = state.sortEntryIndex,
				gameSetTypeId = state.gameSetTypeId,
				gameSetTargetId = state.gameSetTargetId,
				linkId = state.linkId,
				linkType = state.linkType,
				linkStatus = state.linkStatus,
				conversationId = state.conversationId,
				joinAttemptId = state.joinAttemptId,
				friendId = state.friendId,
				pageName = state.pageName,
				rowOnPage = state.rowOnPage,
				appliedFilters = state.appliedFilters,
				topicDataPosition = state.topicDataPosition,
				nativeAdData = state.nativeAdData,
				interactionUuid = state.interactionUuid,
				contentType = state.contentType,
				actionType = state.actionType,
				positionInRow = state.positionInRow,
				rowNumber = state.rowNumber,
				feedRowNumber = state.feedRowNumber,
				heroUnitId = state.heroUnitId,
				mobileAdvertisingId =
					if FFlagLuaAppGamePlayIntentEventMobileAdsId then state.mobileAdvertisingId else nil,

				loadSource = state.loadSource,
				launchData = if state.launchData then state.launchData else nil,
				sortSubId = state.sortSubId,
				tileType = state.tileType,
			},
			legacyOverrideTargetForEventIngest = getPlatformTarget(),
		})
	end
end