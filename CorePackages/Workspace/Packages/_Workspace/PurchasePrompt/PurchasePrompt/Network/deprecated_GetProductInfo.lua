local Package = script.Parent.Parent

local PurchaseError = require(Package.Enums.PurchaseError)
local Promise = require(Package.Promise)

local function deprecated_GetProductInfo(player, p, direction)
	return player.getProductInfo(p, direction):catch(function(_)
		return Promise.reject(PurchaseError.UnknownFailureNoItemName)
	end)
end

return deprecated_GetProductInfo