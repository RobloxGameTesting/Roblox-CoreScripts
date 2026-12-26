local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage

local DataHydration = require(parent.DataHydration)

local FFlagSduiSubscriptionCellPostPurchaseSync = require(parent.SharedFlags).FFlagSduiSubscriptionCellPostPurchaseSync

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local function buildSubscriptionProductInfo(actionParams)
	return {
		name = actionParams.name or "",
		description = actionParams.description or "",
		iconImageAssetId = tonumber(actionParams.imageAssetId) or 0,
		subscriptionPeriod = actionParams.periodType or "",
		displayPrice = actionParams.priceDisplay or "",
		priceInRobux = tonumber(actionParams.priceInRobux),
		priceTier = tonumber(actionParams.priceTier) or 0,
		subscriptionProviderName = actionParams.creatorName or "",
		subscriptionProviderId = actionParams.universeId,
		isForSale = true,
		subscriptionTargetKey = actionParams.subscriptionId,
	}
end

local function SduiOpenSubscriptionPurchasePageAction(player, _, p)
	local logger = p.dependencies.logger
	local appPage = p.appPage

	local actionParams = player and player.actionParams
	if actionParams == nil then
		logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenSubscriptionPurchasePage,
			message = "Missing actionParams",
		}, appPage)
		return
	end

	local subscriptionId = actionParams.subscriptionId
	local universeId = actionParams.universeId

	if typeof(subscriptionId) ~= "string" or subscriptionId == "" then
		logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenSubscriptionPurchasePage,
			message = "Missing or invalid subscriptionId",
			propName = "subscriptionId",
		}, appPage)
		return
	end

	if typeof(universeId) ~= "string" or universeId == "" then
		logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenSubscriptionPurchasePage,
			message = "Missing or invalid universeId",
			propName = "universeId",
		}, appPage)
		return
	end

	local thumbnailString = actionParams.thumbnailString or ""
	local isSubscribed = actionParams.isSubscribed == true
	local extraProps = {
		subscriptionPurchaseProductInfo = buildSubscriptionProductInfo(actionParams),

		thumbnailString = thumbnailString,
		isSubScribed = isSubscribed,
		isSubscribed = isSubscribed,
		creatorName = actionParams.creatorName,
		creatorVerified = actionParams.creatorVerified,
		onPurchaseSuccess = if FFlagSduiSubscriptionCellPostPurchaseSync
			then function()
				DataHydration.Game.getGameSubscriptionStore(false).updateGameSubscriptionInfo(subscriptionId, {
					isSubscribed = true,
				})
			end
			else nil,
	}

	local navigation = p.dependencies.getNavigation()
	navigation.push(AppPage.SubscriptionPurchase, { extraProps = extraProps })
end

return SduiOpenSubscriptionPurchasePageAction