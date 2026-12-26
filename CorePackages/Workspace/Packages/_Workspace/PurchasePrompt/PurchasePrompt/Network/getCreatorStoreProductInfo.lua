local Package = script.Parent.Parent

local PurchaseError = require(Package.Enums.PurchaseError)
local Promise = require(Package.Promise)

local function getCreatorStoreProductInfo(player, p: number, direction: string)
	return player.getCreatorStoreProductInfo(p, direction)
		:andThen(function(p)
			return Promise.resolve(p)
		end)
		:catch(function(_)
			return Promise.reject(PurchaseError.UnknownFailure)
		end)
end

return getCreatorStoreProductInfo