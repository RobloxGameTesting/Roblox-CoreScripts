local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local mutedError = require(parent.Loggers).mutedError

local PurchaseItemsSuccess = require(AvatarExperienceCatalog.State.Actions.PurchaseItemsSuccess)

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local UnifiedSelectionListStore = AvatarExperienceAnalytics.Store.UnifiedSelectionListStore
local sendUnifiedEventsForMultiItemShopping = AvatarExperienceAnalytics.sendUnifiedEventsForMultiItemShopping
local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums
local getUnifiedEventsForMIS = AvatarExperienceAnalytics.Utils.getUnifiedEventsForMIS
local CartIdService = AvatarExperienceAnalytics.Lib.CartIdService
local AvatarScreenProperties = AvatarExperienceNavigation.AvatarRoute.AvatarScreenProperties

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMISEnableMultiShoppingUnifiedEvents = AvatarExperienceFlags.FFlagAXMISEnableMultiShoppingUnifiedEvents
local FFlagAXUnifiedEventStrictPayloads = AvatarExperienceFlags.FFlagAXUnifiedEventStrictPayloads
local FFlagAXMISSaveWearFix = AvatarExperienceFlags.FFlagAXMISSaveWearFix
local FFlagAXBackgroundsCustomizeHydration = AvatarExperienceFlags.FFlagAXBackgroundsCustomizeHydration

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local applyProfileConfiguration = require(parent.AvatarExperienceRodux).Actions.ApplyProfileConfiguration

local AvatarBackground = AvatarExperienceCommon.Constants.ASSET_TYPE_NAME_TO_ID_STRING.AvatarBackground

local function maybeApplyPurchasedBackground(object, equippableAssets)
	local assetId
	for _, equippableAsset in equippableAssets do
		if equippableAsset.assetTypeId == AvatarBackground then
			assetId = tonumber(equippableAsset.assetId)
		end
	end
	if assetId then
		object:dispatch(applyProfileConfiguration({ BackgroundAssetId = assetId }))
	end
end

local FFlagSignalsNavP3gAvatarExperience = require(parent.SharedFlags).FFlagSignalsNavP3gAvatarExperience
local GetLegacyNavigationStore = require(parent.NavigationRodux).GetLegacyNavigationStore

if FFlagAXMISEnableMultiShoppingUnifiedEvents then
	return function(
		items,
		equippableAssets,
		replaceAllEquippedAssets,
		bodyColor3s,
		bodyScales,
		bodyPartColorRangeIds,
		p,
		callback,
		p2,
		p3,
		p4,
		callback2
	)
		return function(object, _)
			local state = object:getState()

			local routeName

			if FFlagSignalsNavP3gAvatarExperience then
				local currentRoute = GetLegacyNavigationStore(false).getCurrentRoute(false)
				routeName = currentRoute and currentRoute.routeName
			else
				routeName = state.Navigation
					and state.Navigation.currentRoute
					and state.Navigation.currentRoute.routeName
			end
			local avatarScreenProperty = AvatarScreenProperties[routeName]

			local unifiedLoggingSurface = if avatarScreenProperty and avatarScreenProperty.analyticsData
				then avatarScreenProperty.analyticsData.unifiedLoggingSurface
				else nil

			local success = pcall(function()
				if p3 then
					local lookAnalyticsInfo = state.AvatarExperience.AvatarScene.OutfitTryOn.LookAnalyticsInfo
					p3.isOrganicLook = lookAnalyticsInfo == nil
				end

				if p4 then
					local makeupLookAnalyticsInfo = state.AvatarExperience.AvatarScene.OutfitTryOn.MakeupLookAnalyticsInfo
					p4.isOrganicLook = makeupLookAnalyticsInfo == nil
				end

				local unifiedEvents, v = getUnifiedEventsForMIS(
					items,
					p,
					p3,
					p4,
					UnifiedEventLogEnums.MarketplaceUnifiedAction.PURCHASE_SUCCESS,
					if FFlagAXUnifiedEventStrictPayloads then unifiedLoggingSurface else nil,
					if FFlagAXUnifiedEventStrictPayloads then state.AvatarExperience.AvatarScene.OutfitTryOn.LookAnalyticsInfo else nil,
					if FFlagAXUnifiedEventStrictPayloads then state.AvatarExperience.AvatarScene.OutfitTryOn.MakeupLookAnalyticsInfo else nil
				)

				sendUnifiedEventsForMultiItemShopping(
					unifiedEvents,
					unifiedLoggingSurface,
					if FFlagAXUnifiedEventStrictPayloads then v else nil
				)
			end)
			if not success then
				mutedError("Failed to send unified events for multi-item shopping purchase success")
			end

			CartIdService.refreshCartId()
			UnifiedSelectionListStore.clearSelectionList()

			local instance = if FFlagAXMISSaveWearFix and callback2 then callback2(state, p) else nil

			local ordersByAssetId = {}
			if FFlagAXMISSaveWearFix and instance then
				for _, makeupDescription in instance:GetChildren() do
					if makeupDescription:IsA("MakeupDescription") then
						ordersByAssetId[tostring(makeupDescription.assetId)] = makeupDescription.order
					end
				end
			end

			if bodyScales == nil then
				local result = callback(state, p)
				bodyScales = if result then result.scales else nil
			end

			object:dispatch(PurchaseItemsSuccess({
				items = items,
				equippableAssets = equippableAssets,
				replaceAllEquippedAssets = replaceAllEquippedAssets,
				shouldClearEquippedMakeup = if FFlagAXMISSaveWearFix then p2 else nil,
				bodyColor3s = bodyColor3s,
				bodyScales = bodyScales,
				bodyPartColorRangeIds = bodyPartColorRangeIds,
				makeupAssetsOnHumanoid = if FFlagAXMISSaveWearFix then ordersByAssetId else nil,
			}))

			if FFlagAXBackgroundsCustomizeHydration then
				maybeApplyPurchasedBackground(object, equippableAssets)
			end
		end
	end
end

return function(
	items,
	equippableAssets,
	replaceAllEquippedAssets,
	bodyColor3s,
	bodyScales,
	bodyPartColorRangeIds,
	p,
	callback,
	shouldClearEquippedMakeup
)
	return function(object, _)
		local state = object:getState()

		if bodyScales == nil then
			local result = callback(state, p)
			bodyScales = if result then result.scales else nil
		end

		object:dispatch(PurchaseItemsSuccess({
			items = items,
			equippableAssets = equippableAssets,
			replaceAllEquippedAssets = replaceAllEquippedAssets,
			shouldClearEquippedMakeup = shouldClearEquippedMakeup,
			bodyColor3s = bodyColor3s,
			bodyScales = bodyScales,
			bodyPartColorRangeIds = bodyPartColorRangeIds,
		}))

		if FFlagAXBackgroundsCustomizeHydration then
			maybeApplyPurchasedBackground(object, equippableAssets)
		end
	end
end