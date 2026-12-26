local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local AXUnifiedEventFilter = require(AvatarExperienceAnalytics.AXUnifiedEventFilter)
local UnifiedEventLogEnums = require(AvatarExperienceAnalytics.UnifiedEventLogEnums)
local UnifiedEventTypes = require(AvatarExperienceAnalytics.Generated.UnifiedEventTypes)
local sendUnifiedEventLog = require(AvatarExperienceAnalytics.sendUnifiedEventLog)
local send = require(AvatarExperienceAnalytics.sendPassthroughUnifiedEventLog).send
local UnifiedEventLoggingUtils = require(AvatarExperienceAnalytics.Utils.UnifiedEventLoggingUtils)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXUnifiedEventCounters = AvatarExperienceFlags.FFlagAXUnifiedEventCounters
local FFlagAXUnifiedEventStrictPayloads = AvatarExperienceFlags.FFlagAXUnifiedEventStrictPayloads
local unifiedLoggingSurface = require(parent.AvatarExperienceNavigation).Enums.UnifiedLoggingSurface
local discoveryTabCategory = require(parent.AvatarExperienceNavigation).Enums.DiscoveryTabCategory
local AppPage = require(parent.RobloxAppEnums).AppPage
local FFlagAppIaHomeCampaignSubTab = require(parent.SharedFlags).FFlagAppIaHomeCampaignSubTab

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiLogger = SduiCoreSystem.SduiLogger
local findAnalyticsFieldInAncestors = SduiCoreSystem.findAnalyticsFieldInAncestors

local findCollectionItemInstances = require(script.Parent.findCollectionItemInstances)

local v = {}

local MarketplaceUnifiedAction = UnifiedEventLogEnums.MarketplaceUnifiedAction
local MarketplaceUnifiedItemType = UnifiedEventLogEnums.MarketplaceUnifiedItemType

local function gridPosition(x: number, p: number?): (number, number) -- 1 equivalent call inferred from this helper
	if not p or p <= 0 then
		return 1, x
	end
	local rounded = math.ceil(x / p)
	local v = (x - 1) % p + 1
	return rounded, v
end

local function SduiMarketplaceItemImpressionsHandler(p, list, dict, analyticsData, value: number?, p2: string?)
	if #list == 0 or #(dict or v) == 0 then
		SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToLogMarketplaceItemImpressions, {
			name = "SduiMarketplaceItemImpressionsHandler",
			message = `No entries to log: impressionIndexes={#list}, itemAnalyticsDatas={#(dict or v)}`,
		}, p.appPage)
		return 0
	end

	local v2 = { analyticsData = analyticsData }
	local analyticsFieldInAncestors = findAnalyticsFieldInAncestors("surface", v2)
	local analyticsFieldInAncestors2 = findAnalyticsFieldInAncestors("itemType", v2)
	local analyticsFieldInAncestors3 = findAnalyticsFieldInAncestors("universeId", v2)
	local analyticsFieldInAncestors4 = findAnalyticsFieldInAncestors("itemsPerRow", v2)
	local universeId = if analyticsFieldInAncestors3 ~= nil then tonumber(analyticsFieldInAncestors3) else nil
	local v3 = if analyticsFieldInAncestors4 ~= nil then tonumber(analyticsFieldInAncestors4) else nil

	local surface = if analyticsFieldInAncestors ~= nil then unifiedLoggingSurface[analyticsFieldInAncestors] else nil
	local itemType
	if analyticsFieldInAncestors2 ~= nil then
		itemType = MarketplaceUnifiedItemType[analyticsFieldInAncestors2]
	end

	if not surface then
		SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToLogMarketplaceItemImpressions, {
			name = "SduiMarketplaceItemImpressionsHandler",
			message = `Missing or unknown surface on analytics data: {tostring(analyticsFieldInAncestors)}`,
		}, p.appPage)
		return 0
	end
	if not itemType then
		SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToLogMarketplaceItemImpressions, {
			name = "SduiMarketplaceItemImpressionsHandler",
			message = `Missing or unknown itemType on analytics data: {tostring(analyticsFieldInAncestors2)}`,
		}, p.appPage)
		return 0
	end

	local campaign
	if FFlagAppIaHomeCampaignSubTab and p.appPage == AppPage.Campaign then
		campaign = discoveryTabCategory.CAMPAIGN
	end

	local collectionItemInstances = findCollectionItemInstances(p2)
	local count = 0

	for _, item in list do
		local entry = dict[item]
		if entry == nil then
			continue
		end

		local sum = (value or 0) + item
		local gridPositionRow, gridPositionColumn = gridPosition(sum, v3) -- inferred equivalent call

		if FFlagAXUnifiedEventStrictPayloads then
			local collectionItemInstance = collectionItemInstances[item]
			local screenSize
			if collectionItemInstance then
				screenSize = UnifiedEventLoggingUtils.getScreenSize(collectionItemInstance)
			end

			local elementSizeAndPosition
			if collectionItemInstance then
				elementSizeAndPosition = UnifiedEventLoggingUtils.getElementSizeAndPosition(collectionItemInstance)
			end

			local v4 = {
				action = MarketplaceUnifiedAction.ITEM_IMPRESSION,
				surface = surface,
				category = if FFlagAppIaHomeCampaignSubTab then campaign else nil,
				itemType = itemType,
				itemId = entry.id,
				universeId = universeId,
				gridPositionRow = gridPositionRow,
				gridPositionColumn = gridPositionColumn,
				screenSizeWidth = if screenSize then screenSize.screenSizeWidth else nil,
				screenSizeHeight = if screenSize then screenSize.screenSizeHeight else nil,
				elementSizeWidth = if elementSizeAndPosition then elementSizeAndPosition.elementSizeWidth else nil,
				elementSizeHeight = if elementSizeAndPosition then elementSizeAndPosition.elementSizeHeight else nil,
				elementCoordinatesX = if elementSizeAndPosition then elementSizeAndPosition.elementCoordinatesX else nil,

				elementCoordinatesY = if elementSizeAndPosition then elementSizeAndPosition.elementCoordinatesY else nil,

				elementRelativePositionX =
					if elementSizeAndPosition then elementSizeAndPosition.elementRelativePositionX else nil,

				elementRelativePositionY =
					if elementSizeAndPosition then elementSizeAndPosition.elementRelativePositionY else nil,
			}

			local filtered
			if FFlagAXUnifiedEventCounters then
				filtered = AXUnifiedEventFilter.filter(v4)
			else
				AXUnifiedEventFilter.filter(v4)
			end

			send(
				v4,
				nil,
				if FFlagAXUnifiedEventCounters then { filterPassed = filtered } else nil
			)
		else
			local dict2 = {
				action = MarketplaceUnifiedAction.ITEM_IMPRESSION,
				surface = surface,
				category = if FFlagAppIaHomeCampaignSubTab then campaign else nil,
				itemType = itemType,
				itemId = entry.id,
				universeId = universeId,
				gridPositionRow = gridPositionRow,
				gridPositionColumn = gridPositionColumn,
			}
			local collectionItemInstance = collectionItemInstances[item]
			if collectionItemInstance then
				for k, v4 in (UnifiedEventLoggingUtils.getScreenSize(collectionItemInstance)) do
					dict2[k] = v4
				end
				for k, v4 in (UnifiedEventLoggingUtils.getElementSizeAndPosition(collectionItemInstance)) do
					dict2[k] = v4
				end
			end

			local filtered
			if FFlagAXUnifiedEventCounters then
				filtered = AXUnifiedEventFilter.filter(dict2)
			else
				AXUnifiedEventFilter.filter(dict2)
			end
			sendUnifiedEventLog(
				dict2,
				nil,
				if FFlagAXUnifiedEventCounters then { filterPassed = filtered } else nil
			)
		end
		count += 1
	end

	if count == 0 then
		SduiLogger.reportError(
			SduiErrors.SduiErrorType.FailedToLogMarketplaceItemImpressions,
			{ name = "SduiMarketplaceItemImpressionsHandler", message = "No valid items found for impression indexes" },
			p.appPage
		)
	end

	return count
end

return SduiMarketplaceItemImpressionsHandler