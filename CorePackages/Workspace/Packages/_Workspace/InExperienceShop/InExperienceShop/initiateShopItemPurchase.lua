local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local PurchasePrompt = require(parent.PurchasePrompt)
local PurchasePromptLite = require(parent.PurchasePromptLite)
local SharedFlags = require(parent.SharedFlags)

local getShopPurchasePayload = require(InExperienceShop.Utils.getShopPurchasePayload)
local FFlagCategoryLoggingInShopPurchase = require(InExperienceShop.Flags.FFlagCategoryLoggingInShopPurchase)
local FFlagEnableNotificationsBuyModalSurface = require(InExperienceShop.Flags.FFlagEnableNotificationsBuyModalSurface)

local EngineFeatureEnablePurchasePayload = SharedFlags.EngineFeatureEnablePurchasePayload
local FFlagSkipBuyDelayForExperienceShop = SharedFlags.FFlagSkipBuyDelayForExperienceShop

local Types = require(InExperienceShop.Types)

local function initiateShopItemPurchase(id: string, kind, p: string?, p2, p3)
	if tonumber(id) == nil then
		return
	end

	local text

	if FFlagEnableNotificationsBuyModalSurface and p3 == PurchasePromptLite.Enums.ProductPurchaseSurface.TopBarChip then
		text = "topBarChip"
	elseif
		FFlagEnableNotificationsBuyModalSurface
		and p3 == PurchasePromptLite.Enums.ProductPurchaseSurface.Tooltip
	then
		text = "tooltip"
	end

	local shopPurchasePayload
	if EngineFeatureEnablePurchasePayload then
		shopPurchasePayload = getShopPurchasePayload(
			if FFlagCategoryLoggingInShopPurchase then p2 else nil,
			text
		)
	end

	local initiatePurchaseForProductPayload = PurchasePrompt.initiatePurchaseForProductPayload
	local surface
	if FFlagEnableNotificationsBuyModalSurface and p3 ~= nil then
		surface = p3
	elseif p ~= nil then
		local getShopPurchaseAnalyticsSurface = require(InExperienceShop.Analytics.getShopPurchaseAnalyticsSurface)
		surface = getShopPurchaseAnalyticsSurface(p)
	end
	if surface ~= nil then
		local v = { surface = surface }
		initiatePurchaseForProductPayload = function(p)
			PurchasePrompt.initiatePurchaseForProductPayload(p, v)
		end
	end

	if kind == "GamePass" then
		initiatePurchaseForProductPayload({
			id = id,
			kind = "Gamepass",
			purchasePayload = shopPurchasePayload,
			isFromInExperienceShop = if FFlagSkipBuyDelayForExperienceShop then true else nil,
		})
	elseif kind == "Product" then
		initiatePurchaseForProductPayload({
			id = id,
			kind = "Product",
			equipIfPurchased = false,

			purchasePayload = shopPurchasePayload,
			isFromInExperienceShop = if FFlagSkipBuyDelayForExperienceShop then true else nil,
		})
	end
end

return initiateShopItemPurchase