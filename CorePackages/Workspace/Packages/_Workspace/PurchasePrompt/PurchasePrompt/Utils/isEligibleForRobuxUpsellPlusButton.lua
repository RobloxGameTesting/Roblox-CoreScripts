local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local IAPExperience = require(parent.IAPExperience)
local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)

local ProductTypeEnum = require(PurchasePrompt.types).ProductTypeEnum
local FFlagEnableRobuxUpsellPlusButtonExperiment = IAPExperience.Flags.FFlagEnableRobuxUpsellPlusButtonExperiment
local getBlackbirdUpsellBannerProductInfo = require(script.Parent.getBlackbirdUpsellBannerProductInfo)
local shouldShowBlackbirdUpsell = require(script.Parent.shouldShowBlackbirdUpsell)

local kindSet = {
	[ProductTypeEnum.Asset] = true,
	[ProductTypeEnum.Bundle] = true,
	[ProductTypeEnum.Gamepass] = true,
	[ProductTypeEnum.Product] = true,
	[ProductTypeEnum.Look] = true,
}

local function isEligibleForRobuxUpsellPlusButton(flag: boolean?, list, p, p2, p3): boolean
	if not flag then
		return false
	end
	if type(list) ~= "table" or #list == 0 then
		return false
	end

	local blackbirdUpsellBannerProductInfo = getBlackbirdUpsellBannerProductInfo(list)
	if
		blackbirdUpsellBannerProductInfo == nil
		or type(blackbirdUpsellBannerProductInfo.initialDiscountPercentage) ~= "number"
	then
		return false
	end
	if type(p2) ~= "table" or type(p2.basePriceInRobux) ~= "number" then
		return false
	end
	if type(p) ~= "table" then
		return false
	end
	local kind = p.kind
	if type(kind) ~= "string" or not kindSet[kind] then
		return false
	end

	local v = if FFlagEnableRobuxUpsellPlusButtonExperiment then true else nil
	if not shouldShowBlackbirdUpsell(p2, p3, false, p, v) then
		return false
	end

	return true
end

return isEligibleForRobuxUpsellPlusButton