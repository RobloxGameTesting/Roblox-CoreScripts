local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local EdpStoreAnalytics = require(parent.EdpStoreAnalytics)
local EdpStoreAnalyticsLogger = EdpStoreAnalytics.EdpStoreAnalyticsLogger
local StoreEnums = EdpStoreAnalytics.Constants.StoreEnums

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiLogger = SduiCoreSystem.SduiLogger
local findAnalyticsFieldInAncestors = SduiCoreSystem.findAnalyticsFieldInAncestors

local sduiMarketplaceItemImpressionsHandler = require(parent.AvatarExperienceAnalytics).getSduiMarketplaceItemImpressionsHandler()

local function SduiEdpStoreImpressionsHandler(p, items, dict, analyticsData, value: number?, p2: string?)
	local result = sduiMarketplaceItemImpressionsHandler(
		p,
		items,
		dict,
		analyticsData,
		value,
		p2
	)

	if result == 0 then
		return
	end

	local v = { analyticsData = analyticsData }
	local analyticsFieldInAncestors = findAnalyticsFieldInAncestors("itemType", v)
	local analyticsFieldInAncestors2 = findAnalyticsFieldInAncestors("edpLocationType", v)
	local analyticsFieldInAncestors3 = findAnalyticsFieldInAncestors("universeId", v)
	local universeId = if analyticsFieldInAncestors3 ~= nil then tonumber(analyticsFieldInAncestors3) else nil

	if not analyticsFieldInAncestors then
		SduiLogger.reportError(
			SduiErrors.SduiErrorType.FailedToLogExperienceStoreImpressions,
			{ name = "SduiEdpStoreImpressionsHandler", message = "Missing itemType on collectionAnalyticsData" },
			p.appPage
		)
		return
	end

	for _, item in items do
		local entry = dict[item]
		if entry == nil then
			continue
		end
		local layoutOrder = (value or 0) + item

		EdpStoreAnalyticsLogger.logImpression({
			actionType = StoreEnums.ActionType.Impression,
			productType = analyticsFieldInAncestors,
			locationType = analyticsFieldInAncestors2,
			universeId = universeId,
			layoutOrder = layoutOrder,
		})
	end

	EdpStoreAnalyticsLogger.logExperienceStoreExposure()
end

return SduiEdpStoreImpressionsHandler