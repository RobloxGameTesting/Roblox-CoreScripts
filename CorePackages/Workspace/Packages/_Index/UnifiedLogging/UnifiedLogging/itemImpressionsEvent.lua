local HttpService = game:GetService("HttpService")
local TelemetryService = game:GetService("TelemetryService")
local UnifiedLogging = script:FindFirstAncestor("UnifiedLogging")
local parent = UnifiedLogging.Parent

local Cryo = require(parent.Cryo)
local getPlatformTarget = require(parent.Analytics).getPlatformTarget
local t = require(parent.t)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local ContentType = require(UnifiedLogging.ContentType)

local FFlagLuaAppLoosenCollectionIdTypeInterface = require(parent.SharedFlags).FFlagLuaAppLoosenCollectionIdTypeInterface
local FFlagProfilePlatformEnableImpressions = require(parent.SharedFlags).FFlagProfilePlatformEnableImpressions
local FFlagItemImpressionsAddGameMetadata = require(parent.SharedFlags).FFlagItemImpressionsAddGameMetadata
local FFlagEnableTopSongsSort = require(parent.SharedFlags).FFlagEnableTopSongsSort

local FFlagLuaAppMigrateItemEventsTelemetryService = require(parent.SharedFlags).FFlagLuaAppMigrateItemEventsTelemetryService

local FFlagLuaAppItemEventsTelemetryServiceShadowTraffic = require(parent.SharedFlags).FFlagLuaAppItemEventsTelemetryServiceShadowTraffic
local FFlagLuaAppItemImpressionsInteractionUuid = require(script.Parent.FFlagLuaAppItemImpressionsInteractionUuid)

local throttlingPercentage = game:DefineFastInt("LuaAppItemImpressionsEventThrottlingHundredthsPercent", 10000)

local throttlingPercentage2 = game:DefineFastInt("LuaAppItemImpressionsShadowThrottlingHundredthsPercent", 10000)

local v
if FFlagLuaAppMigrateItemEventsTelemetryService then
	v = {
		eventName = "itemImpressions",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 26, 2, 4 },
		description = "Fires when items become visible to the user, primarily through SDUI",
	}
end

local v2
if FFlagLuaAppItemEventsTelemetryServiceShadowTraffic then
	v2 = {
		eventName = "itemImpressionsShadow",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage2,
		lastUpdated = { 26, 3, 4 },
		description = "Shadow traffic for itemImpressions event recovery percentage",
	}
end

local intersection

local union = t.union(
	t.interface({
		collectionId = if FFlagLuaAppLoosenCollectionIdTypeInterface then t.union(t.string, t.number) else t.number,
		collectionIdStr = t.optional(t.string),
	}),
	t.interface({
		collectionId = t.optional(
			if FFlagLuaAppLoosenCollectionIdTypeInterface then t.union(t.string, t.number) else t.number
		),
		collectionIdStr = t.string,
	})
)

local v3 = {
	collectionPosition = t.number,
	totalNumberOfItems = t.number,
	contentType = t.string,
	interactionUuid = if FFlagLuaAppItemImpressionsInteractionUuid then t.optional(t.string) else nil,

	itemIds = t.string,
	itemPositions = t.string,
	rowNumbers = t.optional(t.string),
	feedRowNumbers = t.optional(t.string),
	positionsInRow = t.optional(t.string),
	positionsInTopic = t.optional(t.string),
}

local intersection2 = t.intersection(union, t.interface(v3))
local intersection3 = t.intersection(
	union,
	t.interface(Cryo.Dictionary.join(v3, {
		sourceCarousel = t.string,

		friendStatuses = t.string,
		presences = t.string,
		presenceUniverseIds = t.string,
	}))
)

if FFlagItemImpressionsAddGameMetadata then
	intersection = t.intersection(
		union,
		t.interface(Cryo.Dictionary.join(v3, {
			universeId_arr = t.string,
			placeId_arr = t.string,
		}))
	)
end

local intersections = {
	[ContentType.User] = intersection3,
	[ContentType.Game] = if FFlagItemImpressionsAddGameMetadata and FFlagProfilePlatformEnableImpressions
		then intersection
		elseif FFlagProfilePlatformEnableImpressions then intersection2
		else nil,

	[ContentType.Song] = if FFlagEnableTopSongsSort then intersection2 else nil,
	[ContentType.Badge] = intersection2,
}

return function(object, eventContext: string, key: string, customFields)
	if FFlagLuaAppItemImpressionsInteractionUuid and not customFields.interactionUuid then
		customFields.interactionUuid = HttpService:GenerateGUID(false)
	end

	local intersection = intersections[key] or intersection2

	if intersection then
		local success, result = intersection(customFields)
		if not success then
			DiscoveryEventErrorLogger.reportError("ItemImpressionsEventInvalidInterface", result)
		end
	end

	if FFlagLuaAppMigrateItemEventsTelemetryService then
		for k, customField in customFields do
			if type(customField) == "boolean" then
				customFields[k] = customField == true and "true" or customField == false and "false" or nil
			end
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
		object:sendEventDeferred(eventContext, "itemImpressions", customFields)
	end

	if FFlagLuaAppItemEventsTelemetryServiceShadowTraffic then
		local clone = table.clone(customFields)
		for k, v4 in clone do
			if type(v4) == "boolean" then
				clone[k] = v4 == true and "true" or v4 == false and "false" or nil
			end
		end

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