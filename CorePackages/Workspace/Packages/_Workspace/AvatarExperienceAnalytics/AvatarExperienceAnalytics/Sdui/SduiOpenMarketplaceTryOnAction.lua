local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local UnifiedEventEnums = require(parent.UnifiedEventEnums)
local UnifiedEventLogConstants = require(AvatarExperienceAnalytics.UnifiedEventLogConstants)
local UnifiedEventLogEnums = require(AvatarExperienceAnalytics.UnifiedEventLogEnums)
local sendUnifiedEventLog = require(AvatarExperienceAnalytics.sendUnifiedEventLog)
local UnifiedEventCounterAggregator = require(AvatarExperienceAnalytics.Lib.UnifiedEventCounterAggregator)
local AXUnifiedEventFilter = require(AvatarExperienceAnalytics.AXUnifiedEventFilter)
local FFlagAXUnifiedEventCounters = require(parent.AvatarExperienceFlags).FFlagAXUnifiedEventCounters
local FFlagAXUnifiedEventStrictPayloads = require(parent.AvatarExperienceFlags).FFlagAXUnifiedEventStrictPayloads

local avatarScreen = require(parent.AvatarExperienceNavigation).Enums.AvatarScreen
local unifiedLoggingSurface = require(parent.AvatarExperienceNavigation).Enums.UnifiedLoggingSurface
local discoveryTabCategory = require(parent.AvatarExperienceNavigation).Enums.DiscoveryTabCategory
local NavigationRodux = require(parent.NavigationRodux)
local RobloxAppEnums = require(parent.RobloxAppEnums)

local NavigateDown = NavigationRodux.Thunks.NavigateDown
local AppPage = RobloxAppEnums.AppPage

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local findAnalyticsFieldInAncestors = SduiCoreSystem.findAnalyticsFieldInAncestors

local AnalyticsService = require(AvatarExperienceAnalytics.AnalyticsService)
local ImpressionEnums = require(AvatarExperienceAnalytics.Enums.ImpressionEnums)

local SharedFlags = require(parent.SharedFlags)
local FFlagAXEnableHomeTryOnComplexView = SharedFlags.FFlagAXEnableHomeTryOnComplexView
local FFlagAXFixHomeAvatarsUnifiedPurchase = SharedFlags.FFlagAXFixHomeAvatarsUnifiedPurchase
local FFlagAXDiscoveryItemPurchaseAttribution = SharedFlags.FFlagAXDiscoveryItemPurchaseAttribution
local FFlagAppIaHomeCampaignSubTab = SharedFlags.FFlagAppIaHomeCampaignSubTab
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local defineFastFlag = game:DefineFastFlag("AXFixHomepageTryOnScreenAnalytics", false)

local surfaces = {
	[AppPage.Home] = ImpressionEnums.MarketplaceSurfaceType.DISCOVERY_HOMEPAGE,
	[AppPage.SearchPage] = ImpressionEnums.MarketplaceSurfaceType.DISCOVERY_SEARCH_RESULTS,
	[AppPage.Campaign] =
		if FFlagAppIaHomeCampaignSubTab then ImpressionEnums.MarketplaceSurfaceType.DISCOVERY_HOMEPAGE else nil,
}

local byAppPage = {
	[AppPage.Home] = unifiedLoggingSurface.DISCOVERY_HOMEPAGE,
	[AppPage.SearchPage] = unifiedLoggingSurface.DISCOVERY_SEARCH_RESULTS,
	[AppPage.Campaign] = if FFlagAppIaHomeCampaignSubTab then unifiedLoggingSurface.DISCOVERY_HOMEPAGE else nil,
}

local function reportOpenMarketplaceTryOnPropError(p, message: string, propName: string?) -- 5 equivalent calls inferred from this helper
	local state = {
		name = SduiActionType.OpenMarketplaceTryOn,
		message = message,
	}

	if propName ~= nil then
		state.propName = propName
	end

	p.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, state, p.appPage)
end

local function SduiOpenMarketplaceTryOnAction(p, p2, p3)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		reportOpenMarketplaceTryOnPropError(p3, "Missing actionParams") -- inferred equivalent call
		return
	end

	assert(actionParams, "actionParams must exist")

	local itemId = actionParams.itemId
	local itemId2 = tostring(itemId)
	if itemId == nil then
		reportOpenMarketplaceTryOnPropError(p3, `Missing itemId: {itemId2}`, "itemId") -- inferred equivalent call
		return
	end

	local itemType = tostring(actionParams.itemType)
	if itemType ~= "Asset" and itemType ~= "Bundle" and itemType ~= "Look" then
		reportOpenMarketplaceTryOnPropError(p3, `Invalid itemType: {itemType}`, "itemType") -- inferred equivalent call
		return
	end

	local itemType2
	if itemType == "Asset" then
		itemType2 = UnifiedEventLogEnums.MarketplaceUnifiedItemType.ASSET
	elseif itemType == "Bundle" then
		itemType2 = UnifiedEventLogEnums.MarketplaceUnifiedItemType.BUNDLE
	elseif itemType == "Look" then
		itemType2 = UnifiedEventLogEnums.MarketplaceUnifiedItemType.LOOK
	else
		itemType2 = UnifiedEventLogEnums.MarketplaceUnifiedItemType.UNDEFINED_ITEM_TYPE
	end

	local itemSubTypeName = actionParams.itemSubTypeName
	if (itemType == "Asset" or itemType == "Bundle") and itemSubTypeName == nil then
		reportOpenMarketplaceTryOnPropError(p3, `Missing itemSubTypeName: {itemSubTypeName}`, "itemSubTypeName") -- inferred equivalent call
	else
		local itemPrice
		if FFlagAXUnifiedEventCounters then
			itemPrice = tonumber(actionParams.itemPrice)
		else
			itemPrice = actionParams.itemPrice
		end
		if itemPrice == nil then
			reportOpenMarketplaceTryOnPropError(p3, `Missing itemPrice: {itemPrice}`, "itemPrice") -- inferred equivalent call
		end

		local detail = itemType .. itemId2

		local entry = byAppPage[p3.appPage]
		local campaign
		if FFlagAppIaHomeCampaignSubTab and p3.appPage == AppPage.Campaign then
			campaign = discoveryTabCategory.CAMPAIGN
		end

		local analyticsFieldInAncestors
		if FFlagAXFixHomeAvatarsUnifiedPurchase then
			analyticsFieldInAncestors = {
				widgetId = findAnalyticsFieldInAncestors("widgetId", p2),
				widgetType = findAnalyticsFieldInAncestors("widgetType", p2),
				widgetItemIds = findAnalyticsFieldInAncestors("widgetItemIds", p2),
				requestId = findAnalyticsFieldInAncestors("requestId", p2),
				itemPosition = findAnalyticsFieldInAncestors("itemPosition", p2),
			}
		end

		local text = "TryOnScreen"

		local surface = surfaces[p3.appPage]

		if surface == nil then
			p3.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
				name = SduiActionType.OpenMarketplaceTryOn,
				message = `Unsupported appPage for OpenMarketplaceTryOn action: {p3.appPage}`,
			}, p3.appPage)
		else
			local v = {
				actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
				group = "AvatarItemWidgetClick",
				surface = surface,
				item_id = itemId,
				item_type = itemType,
			}
			if not defineFastFlag and p3.appPage == AppPage.Home then
				text = "HomeTryOnScreen"
				v = {
					actionType = ImpressionEnums.ActionType.UI_BUTTON_CLICK,
					group = "HomePageAvatarWidgetClick",
					surface = ImpressionEnums.MarketplaceSurfaceType.HOMEPAGE,
					item_id = itemId,
					item_type = itemType,
				}
			end

			if not FFlagAppIaHomeCampaignSubTab or p3.appPage ~= AppPage.Campaign then
				v.event_sender_api = ImpressionEnums.MarketplaceEventSenderAPI.SEND_ROBLOX_TELEMETRY_EVENT
				AnalyticsService.EventStream:sendTelemetryEvent(text, "marketplaceOrganicFELog", v)
			end

			local v2

			if FFlagAXFixHomeAvatarsUnifiedPurchase then
				local hasRequestId = analyticsFieldInAncestors.widgetId ~= nil
					and analyticsFieldInAncestors.widgetType ~= nil
					and analyticsFieldInAncestors.widgetItemIds ~= nil
					and analyticsFieldInAncestors.requestId ~= nil
				v2 = {
					action = UnifiedEventLogEnums.MarketplaceUnifiedAction.ITEM_SELECTED,
					surface = entry,
					itemId = if FFlagAXUnifiedEventStrictPayloads then itemId2 else itemId,
					itemType = itemType2,
				}
				if hasRequestId then
					if FFlagAXUnifiedEventStrictPayloads then
						v2.widgetId = tostring(analyticsFieldInAncestors.widgetId)
					else
						v2.widgetId = analyticsFieldInAncestors.widgetId
					end
					if FFlagAXUnifiedEventStrictPayloads then
						v2.widgetType = tostring(analyticsFieldInAncestors.widgetType)
					else
						v2.widgetType = analyticsFieldInAncestors.widgetType
					end
					if FFlagAXUnifiedEventStrictPayloads then
						v2.widgetItemIds = tostring(analyticsFieldInAncestors.widgetItemIds)
					else
						v2.widgetItemIds = analyticsFieldInAncestors.widgetItemIds
					end
					if FFlagAXUnifiedEventStrictPayloads then
						v2.requestId = tostring(analyticsFieldInAncestors.requestId)
					else
						v2.requestId = analyticsFieldInAncestors.requestId
					end
					v2.uiTreatmentType = UnifiedEventLogEnums.WidgetUiTreatment.ITEM_GROUP
					v2.widgetItemPrice = itemPrice
				else
					v2.organicItemPrice = itemPrice
				end
			else
				v2 = {
					action = UnifiedEventLogEnums.MarketplaceUnifiedAction.ITEM_SELECTED,
					surface = unifiedLoggingSurface.DISCOVERY_HOMEPAGE,
					itemId = itemId,
					itemType = itemType2,
					widgetId = "DiscoveryHomepageAvatarWidget:1234",
					widgetType = "DiscoveryHomepageAvatarWidget",
					uiTreatmentType = UnifiedEventLogEnums.WidgetUiTreatment.ITEM_GROUP,
					widgetItemPrice = itemPrice,
				}
			end
			v2.category = campaign

			if FFlagAXDiscoveryItemPurchaseAttribution then
				sendUnifiedEventLog(v2)
			else
				if FFlagAXUnifiedEventCounters then
					UnifiedEventCounterAggregator.record(
						v2,
						AXUnifiedEventFilter.filter(v2, { skipReporting = true })
					)
				end

				AnalyticsService.EventStream:sendTelemetryEvent(
					UnifiedEventLogConstants.EVENT_NAME,
					UnifiedEventLogConstants.EVENT_NAME,
					v2
				)
			end
		end

		local v = {
			name = AppPage.AvatarExperienceWrapper,
			detail = detail,
			extraProps = {
				routeName = avatarScreen.TryOnItem,
				params = {
					itemId = itemId2,
					itemType = itemType,
					itemSubTypeName = if itemType ~= "Look" then itemSubTypeName else nil,
					mountAsFullView = false,
					mountAnimation = true,
					showRobuxBalance = true,
					showDropDownTopBar = true,
					fromSurface = entry,
					fromCategory = campaign,
					detail = detail,
					hideTab = true,
					simpleView = p3.appPage == AppPage.Home and not FFlagAXEnableHomeTryOnComplexView,
					shouldNavigateDown = true,

					avatarUnifiedAttribution =
						if FFlagAXFixHomeAvatarsUnifiedPurchase then analyticsFieldInAncestors else nil,
				},
			},
		}

		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			p3.dependencies.dispatch(NavigateDown(v))
		end
	end
end

return SduiOpenMarketplaceTryOnAction