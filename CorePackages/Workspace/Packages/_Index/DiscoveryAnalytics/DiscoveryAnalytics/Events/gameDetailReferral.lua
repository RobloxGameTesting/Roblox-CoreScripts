local HttpService = game:GetService("HttpService")
local AppStorageService = game:GetService("AppStorageService")
local TelemetryService = game:GetService("TelemetryService")
local parent = script:FindFirstAncestor("DiscoveryAnalytics").Parent

local Cryo = require(parent.Cryo)
local getPlatformTarget = require(parent.Analytics).getPlatformTarget
local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger
local FFlagEnableTopSongsSort = require(parent.SharedFlags).FFlagEnableTopSongsSort
local FFlagLuaAppGameDetailEventMobileAdsId = require(parent.SharedFlags).FFlagLuaAppGameDetailEventMobileAdsId

local FFlagLuaAppMigrateGameEventsTelemetryService = require(parent.SharedFlags).FFlagLuaAppMigrateGameEventsTelemetryService

local FFlagLuaAppGameEventsTelemetryServiceShadowTraffic = require(parent.SharedFlags).FFlagLuaAppGameEventsTelemetryServiceShadowTraffic

local throttlingPercentage = game:DefineFastInt("LuaAppGameDetailReferralEventThrottlingHundredthsPercent", 10000)

local throttlingPercentage2 = game:DefineFastInt("LuaAppGameDetailReferralShadowThrottlingHundredthsPercent", 10000)

local v
if FFlagLuaAppMigrateGameEventsTelemetryService then
	v = {
		eventName = "gameDetailReferral",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 26, 2, 4 },
		description = "Fires when the user navigates to game details",
	}
end

local v2
if FFlagLuaAppGameEventsTelemetryServiceShadowTraffic then
	v2 = {
		eventName = "gameDetailReferralShadow",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage2,
		lastUpdated = { 26, 3, 4 },
		description = "Shadow traffic for gameDetailReferral event recovery percentage",
	}
end

local strictInterface = t.strictInterface({
	pg = t.string,
	universeId = t.union(t.string, t.number),
	navigationUniverseId = t.optional(t.string),
	pos = t.optional(t.number),
	pid = t.optional(t.union(t.number, t.string)),
	sortPos = t.optional(t.number),
	ad = t.optional(t.string),
	isAd = t.optional(t.boolean),
	nativeAdData = t.optional(t.string),
	gameSetTargetId = t.optional(t.number),
	gameSetTypeId = t.optional(t.string),
	tis = t.optional(t.number),
	refId = t.optional(t.string),
	src = t.optional(t.string),
	friendId = t.optional(t.string),
	position = t.optional(t.number),
	absolutePosition = t.optional(t.number),
	fromWhere = t.optional(t.string),
	locale = t.optional(t.string),
	conversationId = t.optional(t.number),
	shareLinkType = t.optional(t.string),
	shareLinkId = t.optional(t.string),
	rowOnPage = t.optional(t.number),
	appliedFilters = t.optional(t.string),
	topicDataPosition = t.optional(t.number),
	refSongId = if FFlagEnableTopSongsSort then t.optional(t.string) else nil,
	isSdui = t.optional(t.boolean),
	contentType = t.optional(t.string),
	actionType = t.optional(t.string),
	interactionUuid = t.optional(t.string),
	positionInRow = t.optional(t.number),
	rowNumber = t.optional(t.number),
	heroUnitId = t.optional(t.string),
	loadSource = t.optional(t.string),
	tileType = t.optional(t.string),
	sortSubId = t.optional(t.string),
	analyticsData = t.optional(t.table),
	seeAllFlag = t.optional(t.number),
})

local function addMobileAdvertisingIdToEventParams(customFields) -- 1 equivalent call inferred from this helper
	local mobileAdvertisingId = AppStorageService:GetItem("MobileAdvertisingId")
	if mobileAdvertisingId and mobileAdvertisingId ~= "" then
		customFields.mobileAdvertisingId = mobileAdvertisingId
	end
end

return function(object, eventContext: string, customFields)
	local success, result = strictInterface(customFields)
	if not success then
		DiscoveryEventErrorLogger.reportError("GameDetailReferralInvalidInterface", result)
	end

	if not customFields.interactionUuid then
		customFields.interactionUuid = HttpService:GenerateGUID(false)
	end

	if not customFields.contentType then
		customFields.contentType = "Game"
	end

	if not customFields.actionType then
		customFields.actionType = "OpenGameDetails"
	end

	if FFlagLuaAppGameDetailEventMobileAdsId then
		addMobileAdvertisingIdToEventParams(customFields) -- inferred equivalent call
	end

	if customFields.analyticsData then
		local analyticsData = customFields.analyticsData
		customFields = Cryo.Dictionary.join(analyticsData, customFields, { analyticsData = Cryo.None })
	end

	if FFlagLuaAppMigrateGameEventsTelemetryService then
		customFields.isSdui = customFields.isSdui == true and "true" or customFields.isSdui == false and "false" or nil

		customFields.isAd = customFields.isAd == true and "true" or customFields.isAd == false and "false" or nil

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
		object:sendEventDeferred(eventContext, "gameDetailReferral", customFields)
	end

	if FFlagLuaAppGameEventsTelemetryServiceShadowTraffic then
		local clone = table.clone(customFields)
		clone.isSdui = clone.isSdui == true and "true" or clone.isSdui == false and "false" or clone.isSdui
		clone.isAd = clone.isAd == true and "true" or clone.isAd == false and "false" or clone.isAd

		TelemetryService:LogEvent(v2, {
			eventContext = eventContext,
			standardizedFields = {
				Enum.TelemetryStandardizedField.AddSessionInfo,
				Enum.TelemetryStandardizedField.AddOsInfo,
			},
			customFields = clone,
			legacyOverrideTargetForEventIngest = getPlatformTarget(),
		})
	end
end