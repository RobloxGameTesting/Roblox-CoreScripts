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
local FFlagLuaAppUnifiedLoggingDialogContentType = require(script.Parent.FFlagLuaAppUnifiedLoggingDialogContentType)

local FFlagLuaAppMigrateItemEventsTelemetryService = require(parent.SharedFlags).FFlagLuaAppMigrateItemEventsTelemetryService

local FFlagLuaAppItemEventsTelemetryServiceShadowTraffic = require(parent.SharedFlags).FFlagLuaAppItemEventsTelemetryServiceShadowTraffic

local throttlingPercentage = game:DefineFastInt("LuaAppItemActionEventThrottlingHundredthsPercent", 10000)

local throttlingPercentage2 = game:DefineFastInt("LuaAppItemActionShadowThrottlingHundredthsPercent", 10000)

local v
if FFlagLuaAppMigrateItemEventsTelemetryService then
	v = {
		eventName = "itemAction",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage,
		lastUpdated = { 26, 2, 4 },
		description = "Fires for default user actions, primarily through SDUI",
	}
end

local v2
if FFlagLuaAppItemEventsTelemetryServiceShadowTraffic then
	v2 = {
		eventName = "itemActionShadow",
		backends = { "EventIngest" },
		throttlingPercentage = throttlingPercentage2,
		lastUpdated = { 26, 3, 4 },
		description = "Shadow traffic for itemAction event recovery percentage",
	}
end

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

	itemId = t.optional(t.string),
	itemPosition = t.optional(t.number),
	positionInRow = t.optional(t.number),
	rowNumber = t.optional(t.number),
	feedRowNumber = t.optional(t.number),
	positionInTopic = t.optional(t.number),

	actionType = t.string,
	interactionUuid = t.optional(t.string),
}

local intersection = t.intersection(union, t.interface(v3))
local intersection2 = t.intersection(
	union,
	t.interface(Cryo.Dictionary.join(v3, {
		itemId = t.string,
		itemPosition = t.number,

		sourceCarousel = t.string,

		friendStatus = t.string,
		presence = t.string,
		presenceUniverseId = t.string,
	}))
)

local interface
if FFlagLuaAppUnifiedLoggingDialogContentType then
	interface = t.interface({
		contentType = t.string,
		actionType = t.string,
		interactionUuid = t.optional(t.string),
	})
end

local interfacesByDialog = { [ContentType.User] = intersection2 }
if FFlagLuaAppUnifiedLoggingDialogContentType then
	interfacesByDialog[ContentType.Dialog] = interface
end

return function(object, eventContext: string, key: string, customFields)
	local interface = interfacesByDialog[key] or intersection

	if interface then
		local success, result = interface(customFields)
		if not success then
			DiscoveryEventErrorLogger.reportError("ItemActionEventInvalidInterface", result)
		end
	end

	if not customFields.interactionUuid then
		customFields.interactionUuid = HttpService:GenerateGUID(false)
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
		object:sendEventDeferred(eventContext, "itemAction", customFields)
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