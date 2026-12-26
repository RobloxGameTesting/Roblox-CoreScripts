local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local SharedFlags = require(parent.SharedFlags)

local ProductTypeEnum = require(PurchasePrompt.types).ProductTypeEnum
local initiatePurchase = require(PurchasePrompt.Thunks.initiatePurchase)
local initiateBundlePurchase = require(PurchasePrompt.Thunks.initiateBundlePurchase)

local FFlagUnifiedPurchaseSupportRefetchingLooksAfterUpsell = require(PurchasePrompt.Flags.FFlagUnifiedPurchaseSupportRefetchingLooksAfterUpsell)
local FFlagAXMISWithBlackbird = SharedFlags.FFlagAXMISWithBlackbird
local FFlagLuaAppsEnablePromptVIPServerPurchase = SharedFlags.FFlagLuaAppsEnablePromptVIPServerPurchase

local function dispatchPurchaseForProductPayload(callback, data, _, flag: boolean)
	if data.kind == ProductTypeEnum.Asset then
		callback(
			initiatePurchase(
				data.id,
				Enum.InfoType.Asset,
				data.equipIfPurchased,
				data.isRobloxPurchase,
				data.idempotencyKey,
				nil,
				data.collectibleItemId,
				data.collectibleItemInstanceId,
				data.collectibleProductId,
				data.expectedPrice,
				nil,
				flag
			)
		)
	elseif data.kind == ProductTypeEnum.Gamepass then
		callback(
			initiatePurchase(
				data.id,
				Enum.InfoType.GamePass,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				flag
			)
		)
	elseif data.kind == ProductTypeEnum.Product then
		callback(
			initiatePurchase(
				data.id,
				Enum.InfoType.Product,
				data.equipIfPurchased,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				flag
			)
		)
	elseif data.kind == ProductTypeEnum.Bundle then
		callback(
			initiateBundlePurchase(
				data.id,
				data.idempotencyKey,
				nil,
				data.collectibleItemId,
				data.collectibleItemInstanceId,
				data.collectibleProductId,
				data.expectedPrice,
				flag
			)
		)
	elseif data.kind == ProductTypeEnum.Experience then
		callback(
			initiatePurchase(
				data.universeId,
				ProductTypeEnum.Experience,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				{ name = data.experienceName, imageUrl = data.experienceIconUrl },
				flag
			)
		)
	elseif data.kind == ProductTypeEnum.Look then
		callback(
			initiatePurchase(
				data.id,
				ProductTypeEnum.Look,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				if FFlagUnifiedPurchaseSupportRefetchingLooksAfterUpsell then {
					excludedAssetIds = data.excludedAssetIds,
					excludedBundleIds = data.excludedBundleIds,
					timedOptions = data.timedOptions,
				} else { expectedPrice = data.expectedPrice },
				flag
			)
		)
	elseif FFlagAXMISWithBlackbird and data.kind == ProductTypeEnum.RobuxUpsell then
		callback(
			initiatePurchase(
				data.id,
				ProductTypeEnum.RobuxUpsell,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				false
			)
		)
	elseif data.kind == ProductTypeEnum.DeveloperSubscription then
		callback(
			initiatePurchase(
				data.subscriptionId,
				ProductTypeEnum.DeveloperSubscription,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				data.expectedPrice,
				{
					expectedPrice = data.expectedPrice,
					name = data.name,
					iconImageAssetId = data.iconImageAssetId,
					displayPrice = data.displayPrice,
				},
				flag
			)
		)
	elseif FFlagLuaAppsEnablePromptVIPServerPurchase and data.kind == ProductTypeEnum.VIPServer then
		callback(
			initiatePurchase(
				data.universeId,
				ProductTypeEnum.VIPServer,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				nil,
				flag
			)
		)
	end
end

return dispatchPurchaseForProductPayload