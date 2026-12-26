local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local EdpStoreAnalytics = require(parent.EdpStoreAnalytics)
local EdpStoreAnalyticsLogger = EdpStoreAnalytics.EdpStoreAnalyticsLogger
local StoreEnums = EdpStoreAnalytics.Constants.StoreEnums

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiLogger = SduiCoreSystem.SduiLogger
local findAnalyticsFieldInAncestors = SduiCoreSystem.findAnalyticsFieldInAncestors
local getSduiClientPageScope = SduiCoreSystem.getSduiClientPageScope
local FFlagSduiErrorPaths = require(parent.SharedFlags).FFlagSduiErrorPaths

local sduiMarketplaceItemImpressionsHandler = AvatarExperienceAnalytics.getSduiMarketplaceItemImpressionsHandler()

local MarketplaceUnifiedItemType = UnifiedEventLogEnums.MarketplaceUnifiedItemType

local object = setmetatable({}, { __mode = "k" })

local function SduiDevStoreSeeAllImpressionsHandler(p, list, p2, analyticsData, p3: number?, p4: string?)
	if #list == 0 then
		return
	end

	local v = { analyticsData = analyticsData }

	local analyticsFieldInAncestors = findAnalyticsFieldInAncestors("itemType", v)
	local v2 = if analyticsFieldInAncestors ~= nil then MarketplaceUnifiedItemType[analyticsFieldInAncestors] else nil
	if v2 then
		sduiMarketplaceItemImpressionsHandler(
			p,
			list,
			p2,
			analyticsData,
			p3,
			p4
		)
	end

	local analyticsFieldInAncestors2 = findAnalyticsFieldInAncestors("experienceStoreProductType", v)
	if not analyticsFieldInAncestors2 then
		SduiLogger.reportError(
			SduiErrors.SduiErrorType.FailedToLogExperienceStoreImpressions,
			{
				name = "SduiDevStoreSeeAllImpressionsHandler",
				message = "Missing experienceStoreProductType on collectionAnalyticsData",
			},
			p.appPage
		)
		return
	end

	local text = tostring(analyticsFieldInAncestors2)
	local sduiClientPageScope
	if FFlagSduiErrorPaths and p.configKey then
		sduiClientPageScope = getSduiClientPageScope(p.configKey)
	end

	local v3
	if sduiClientPageScope then
		v3 = sduiClientPageScope.get("devStoreSectionsFired")
	else
		v3 = object[p]
	end
	if not v3 then
		v3 = {}
		if sduiClientPageScope then
			sduiClientPageScope.set("devStoreSectionsFired", v3)
		else
			object[p] = v3
		end
	end
	if v3[text] then
		return
	end
	v3[text] = true

	local analyticsFieldInAncestors3 = findAnalyticsFieldInAncestors("edpLocationType", v)
	local analyticsFieldInAncestors4 = findAnalyticsFieldInAncestors("universeId", v)
	local universeId = if analyticsFieldInAncestors4 ~= nil then tonumber(tostring(analyticsFieldInAncestors4)) else nil

	EdpStoreAnalyticsLogger.logImpression({
		actionType = StoreEnums.ActionType.Impression,
		productType = analyticsFieldInAncestors2,
		locationType = analyticsFieldInAncestors3,
		universeId = universeId,
		layoutOrder = 1,
	})
	EdpStoreAnalyticsLogger.logExperienceStoreExposure()
end

return SduiDevStoreSeeAllImpressionsHandler