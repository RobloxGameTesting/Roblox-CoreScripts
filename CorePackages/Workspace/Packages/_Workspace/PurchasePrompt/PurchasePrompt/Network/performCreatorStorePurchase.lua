local Package = script.Parent.Parent

local PurchaseError = require(Package.Enums.PurchaseError)
local Constants = require(Package.Misc.Constants)
local Promise = require(Package.Promise)

local function performCreatorStorePurchase(player, p, p2)
	return player.performCreatorStorePurchase(p, p2):andThen(function(p)
		if
			p.purchaseTransactionStatus == "PURCHASE_TRANSACTION_STATUS_ALREADY_OWNED"
			or p.purchaseTransactionStatus == "PURCHASE_TRANSACTION_STATUS_SUCCESS"
		then
			return Promise.resolve(p)
		end
		return Promise.reject(PurchaseError.UnknownFailure)
	end, function(_)
		return Promise.reject(PurchaseError.UnknownFailure)
	end)
end

return performCreatorStorePurchase