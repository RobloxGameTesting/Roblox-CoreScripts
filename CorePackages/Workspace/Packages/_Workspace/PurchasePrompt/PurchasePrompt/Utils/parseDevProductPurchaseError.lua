local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)

local function parseDevProductPurchaseError(player)
	if PurchaseError.isMember(player) then
		return player
	end

	if type(player) == "table" and player.errorCode == "PendingProductsLimitExceeded" then
		return PurchaseError.PendingProductsLimitExceeded
	end

	return player
end

return parseDevProductPurchaseError