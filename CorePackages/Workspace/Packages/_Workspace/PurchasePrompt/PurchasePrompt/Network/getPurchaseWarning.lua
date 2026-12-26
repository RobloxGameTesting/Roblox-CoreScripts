local Package = script.Parent.Parent
local PurchaseError = require(Package.Enums.PurchaseError)
local Promise = require(Package.Promise)

local function getPurchaseWarning(player, p: string?, p2: number?, flag: boolean)
	return player.getPurchaseWarning(p, p2, flag)
		:andThen(function(p)
			return Promise.resolve(p)
		end)
		:catch(function(_)
			return Promise.reject(PurchaseError.UnknownFailure)
		end)
end

return getPurchaseWarning