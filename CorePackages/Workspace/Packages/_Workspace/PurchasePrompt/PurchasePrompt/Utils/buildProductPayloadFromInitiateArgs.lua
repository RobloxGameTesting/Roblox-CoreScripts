local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")

local ProductTypeEnum = require(PurchasePrompt.types).ProductTypeEnum

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(PurchasePrompt.Parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase

local function buildProductPayloadFromInitiateArgs(
	player,
	infoType,
	equipIfPurchased: boolean?,
	isRobloxPurchase: boolean?,
	idempotencyKey: string?,
	purchaseAuthToken: string?,
	collectibleItemId: string?,
	collectibleItemInstanceId: string?,
	collectibleProductId: string?,
	expectedPrice: number?,
	options
)
	local options2 = options or {}

	if infoType == Enum.InfoType.Asset then
		return {
			kind = ProductTypeEnum.Asset,
			id = tostring(player),
			equipIfPurchased = equipIfPurchased or false,
			isRobloxPurchase = isRobloxPurchase or false,
			idempotencyKey = idempotencyKey or "",
			purchaseAuthToken = purchaseAuthToken or "",
			collectibleItemId = collectibleItemId or "",
			collectibleItemInstanceId = collectibleItemInstanceId or "",
			collectibleProductId = collectibleProductId or "",
			expectedPrice = expectedPrice or 0,
		}
	elseif infoType == Enum.InfoType.GamePass then
		return {
			kind = ProductTypeEnum.Gamepass,
			id = tostring(player),
		}
	elseif infoType == Enum.InfoType.Product then
		return {
			kind = ProductTypeEnum.Product,
			id = tostring(player),
			equipIfPurchased = equipIfPurchased or false,
			universeId = nil,
		}
	elseif infoType == Enum.InfoType.Bundle then
		return {
			kind = ProductTypeEnum.Bundle,
			id = tostring(player),
			idempotencyKey = idempotencyKey or "",
			collectibleItemId = collectibleItemId or "",
			collectibleItemInstanceId = collectibleItemInstanceId or "",
			collectibleProductId = collectibleProductId or "",
			expectedPrice = expectedPrice or 0,
		}
	elseif infoType == ProductTypeEnum.Experience then
		return {
			kind = ProductTypeEnum.Experience,
			universeId = tostring(player),
			experienceName = options2.name or "",
			experienceIconUrl = options2.imageUrl or "",
		}
	elseif infoType == ProductTypeEnum.Look then
		return {
			kind = ProductTypeEnum.Look,
			id = tostring(player),
			expectedPrice = options2.expectedPrice or expectedPrice or 0,
			salesLocationId = 0,
			excludedAssetIds = {},
			excludedBundleIds = {},
		}
	end
	if FFlagLuaAppsEnablePromptVIPServerPurchase and infoType == ProductTypeEnum.VIPServer then
		return {
			kind = ProductTypeEnum.VIPServer,
			universeId = player,
		}
	end
	return nil
end

return buildProductPayloadFromInitiateArgs