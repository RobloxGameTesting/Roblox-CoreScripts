local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local DataHydration = require(parent.DataHydration)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local SduiActionType = SduiCoreSystem.SduiActionType
local getSduiActionHandlerRegistry = SduiCoreSystem.getSduiActionHandlerRegistry

local GameItemDetailsLegacySubscriptionCreatorMissingCounter = require(ExperienceStoreServerDrivenUi.Events.GameItemDetailsLegacySubscriptionCreatorMissingCounter)
local GameItemType = require(ExperienceStoreServerDrivenUi.Utils.GameItemType)
local logCounter = require(ExperienceStoreServerDrivenUi.Utils.logCounter)
local refreshStoreForGameItem = require(ExperienceStoreServerDrivenUi.Utils.refreshStoreForGameItem)

local FFlagSduiSubscriptionCellPostPurchaseSync = require(parent.SharedFlags).FFlagSduiSubscriptionCellPostPurchaseSync

local function getCreatorInfo(universeId: string)
	local data = DataHydration.Game.getGameInfoStore(false).getGameInfo(universeId).data(false)
	if data == nil or data.creatorType == nil or data.creatorId == nil then
		return nil
	end

	local text = `{data.creatorType}_{data.creatorId}`
	return DataHydration.Creator.getCreatorInfoStore(false).getCreatorInfo(text).data(false)
end

local function openSubscriptionPurchasePage(player, data): string?
	local itemId = data.itemId

	local data2 = DataHydration.Game.getGameSubscriptionStore(false).getGameSubscriptionInfo(itemId).data(false)
	if data2 == nil then
		return "Subscription isn't hydrated"
	end

	if (tonumber(data2.priceInRobux) or 0) <= 0 and (tonumber(data2.priceTier) or 0) <= 0 then
		return "Subscription price isn't hydrated"
	end
	local creatorInfo = getCreatorInfo(data.universeId)
	local creatorName = creatorInfo and creatorInfo.creatorName or ""

	if creatorName == "" then
		logCounter(GameItemDetailsLegacySubscriptionCreatorMissingCounter)
	end

	local imageAssetId = tonumber(data2.imageAssetId)
	local isSubscribed = data2.isSubscribed == true

	player.dependencies.getNavigation().push(AppPage.SubscriptionPurchase, {
		extraProps = {
			subscriptionPurchaseProductInfo = {
				name = data2.name or "",
				description = data2.description or "",
				iconImageAssetId = imageAssetId or 0,
				subscriptionPeriod = data2.periodType or "",
				displayPrice = data2.priceDisplay or "",
				priceInRobux = tonumber(data2.priceInRobux),
				priceTier = tonumber(data2.priceTier) or 0,
				subscriptionProviderName = creatorName,
				subscriptionProviderId = data.universeId,
				isForSale = true,
				subscriptionTargetKey = itemId,
			},
			thumbnailString = if imageAssetId then `rbxthumb://type=Asset&id={imageAssetId}&w=420&h=420` else "",
			isSubScribed = isSubscribed,
			isSubscribed = isSubscribed,
			creatorName = creatorInfo and creatorInfo.creatorName,
			creatorVerified = creatorInfo and creatorInfo.isVerified,
			onPurchaseSuccess = if FFlagSduiSubscriptionCellPostPurchaseSync
				then function()
					DataHydration.Game.getGameSubscriptionStore(false).updateGameSubscriptionInfo(itemId, {
						id = data2.id,
						isSubscribed = true,
					})
				end
				else nil,
		},
	})

	return nil
end

local function openLink(p, p2, data): string?
	local actionHandlerConfig = getSduiActionHandlerRegistry().getActionHandlerConfig(SduiActionType.Link)
	if actionHandlerConfig == nil or actionHandlerConfig.handler == nil then
		return "Link action isn't registered"
	end
	local url
	if data.itemType == GameItemType.GamePass then
		url = UrlBuilder.game.info.pass({ passId = data.itemId })
	else
		url = UrlBuilder.economy.info.developerProduct({
			universeId = data.universeId,
			productId = data.itemId,
		})
	end
	actionHandlerConfig.handler({
		actionType = SduiActionType.Link,
		actionParams = {
			url = url,
			onWebviewClose = function()
				refreshStoreForGameItem(data)
			end,
		},
	}, p2, p)
	return nil
end

local function navigateToLegacyGameItemPage(p, p2, data)
	if data.itemType == GameItemType.Subscription then
		return openSubscriptionPurchasePage(p, data)
	end
	return openLink(p, p2, data)
end

return navigateToLegacyGameItemPage