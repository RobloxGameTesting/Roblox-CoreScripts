local Package = script.Parent.Parent

local PurchaseError = require(Package.Enums.PurchaseError)
local Promise = require(Package.Promise)

local function getCatalogItemDetails(p, p2: number, p3: string)
	return p.getCatalogItemDetails(p2, p3)
		:andThen(function(p)
			return Promise.resolve(p)
		end)
		:catch(function(_)
			return Promise.reject(PurchaseError.UnknownFailure)
		end)
end

return getCatalogItemDetails