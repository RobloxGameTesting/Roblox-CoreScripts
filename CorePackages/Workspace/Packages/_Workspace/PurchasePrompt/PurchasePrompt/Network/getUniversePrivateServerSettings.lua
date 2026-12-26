local Package = script.Parent.Parent
local PurchaseError = require(Package.Enums.PurchaseError)
local Promise = require(Package.Promise)

local function getUniversePrivateServerSettings(player, p: number)
	return player.getUniversePrivateServerSettings(p):andThen(function(p)
		local privateServerData = p.privateServerData
		if privateServerData == nil then
			return Promise.reject(PurchaseError.UnknownFailureNoItemName)
		elseif privateServerData.isAvailable == false then
			return Promise.reject(PurchaseError.VIPServerUnavailable)
		end
		return Promise.resolve(p)
	end, function()
		return Promise.reject(PurchaseError.UnknownFailureNoItemName)
	end)
end

return getUniversePrivateServerSettings