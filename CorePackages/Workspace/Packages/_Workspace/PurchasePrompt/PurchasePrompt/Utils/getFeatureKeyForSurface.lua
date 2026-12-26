local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PurchasePromptLite = require(parent.PurchasePromptLite)
local ProductPurchaseSurface = PurchasePromptLite.Enums.ProductPurchaseSurface

local FFlagEnforceRobloxShopForAllSurfaces = require(PurchasePrompt.Flags.FFlagEnforceRobloxShopForAllSurfaces)

local list = {
	ProductPurchaseSurface.InExperienceShopHome,
	ProductPurchaseSurface.InExperienceShopSearch,
	ProductPurchaseSurface.InExperienceShopDetails,
}

local function getFeatureKeyForSurface(p): string
	if FFlagEnforceRobloxShopForAllSurfaces then
		return "ROBLOX_SHOP"
	end
	return p ~= nil and table.find(list, p) ~= nil and "ROBLOX_SHOP" or "DEVELOPER_SHOP"
end

return getFeatureKeyForSurface