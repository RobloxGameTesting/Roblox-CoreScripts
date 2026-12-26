local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local UnifiedEventLogEnums = require(script.Parent.UnifiedEventLogEnums)
local unifiedLoggingSurface = require(parent.AvatarExperienceNavigation).Enums.UnifiedLoggingSurface
local mutedError = require(parent.Loggers).mutedError
local sendAXCounterV2 = require(script.Parent.sendAXCounterV2)
local UnifiedEventTypes = require(script.Parent.Generated.UnifiedEventTypes)
local FFlagAXUnifiedEventStrictPayloads = require(parent.AvatarExperienceFlags).FFlagAXUnifiedEventStrictPayloads
local FFlagUserLibrary = require(parent.SharedFlags).FFlagUserLibrary

local UnifiedEventEnums = require(parent.UnifiedEventEnums)

local function buildDiscoveryPurchaseAttempt(data)
	local surface = data.surface
	local v = surface == unifiedLoggingSurface.DISCOVERY_HOMEPAGE
		or surface == unifiedLoggingSurface.DISCOVERY_SEARCH_RESULTS
		or FFlagUserLibrary and surface == unifiedLoggingSurface.USER_LIBRARY

	if not v or data.hasWidgetAttribution then
		return nil
	end

	if data.itemId == nil then
		local v2 = {
			reason = "missingItemId",
			surface = tostring(surface),
			itemType = tostring(data.itemType),
			assetType = tostring(data.assetType),
			bundleType = tostring(data.bundleType),
			hasItemPrice = tostring(data.itemPrice ~= nil),
		}
		mutedError("buildDiscoveryPurchaseAttempt: dropped discovery PURCHASE_ATTEMPT with no itemId", v2)
		sendAXCounterV2("DiscoveryPurchaseAttemptDropped", v2)
		return nil
	end

	return {
		action = UnifiedEventLogEnums.MarketplaceUnifiedAction.PURCHASE_ATTEMPT,
		itemId = if FFlagAXUnifiedEventStrictPayloads then tostring(data.itemId) else data.itemId,
		itemType = data.itemType,
		surface =
			if FFlagAXUnifiedEventStrictPayloads then surface or unifiedLoggingSurface.UNDEFINED_SURFACE else surface,

		organicItemPrice = data.itemPrice,
		assetType = data.assetType,
		bundleType = data.bundleType,
		cartId = data.cartId,
		category = data.category,
	}
end

return buildDiscoveryPurchaseAttempt