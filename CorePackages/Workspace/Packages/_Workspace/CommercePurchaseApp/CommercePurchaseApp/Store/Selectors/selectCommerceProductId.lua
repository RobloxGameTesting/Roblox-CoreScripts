local CommercePurchaseApp = script:FindFirstAncestor("CommercePurchaseApp")

local Types = require(CommercePurchaseApp.Store.Types)

local function selectCommerceProductId(player)
	return player.commercePurchaseState.commerceProductId
end

return selectCommerceProductId