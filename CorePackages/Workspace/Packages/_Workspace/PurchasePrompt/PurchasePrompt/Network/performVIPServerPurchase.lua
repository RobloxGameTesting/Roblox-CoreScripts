local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local Promise = require(PurchasePrompt.Promise)
local IAPExperience = require(parent.IAPExperience)
local types = require(PurchasePrompt.types)
local parseVIPServerPurchaseError = require(PurchasePrompt.Utils.parseVIPServerPurchaseError)

local isEconomicRestrictionResponse = IAPExperience.Utility.isEconomicRestrictionResponse

local function performVIPServerPurchase(player, p: number, p2)
	return player.performVIPServerPurchase(p, p2):andThen(function(err)
		if isEconomicRestrictionResponse(err) then
			return Promise.reject(err)
		end

		local vipServerPurchaseError = parseVIPServerPurchaseError(err)
		if PurchaseError.isMember(vipServerPurchaseError) then
			return Promise.reject(vipServerPurchaseError)
		end

		if type(err) ~= "table" or type(err.vipServerId) ~= "number" then
			return Promise.reject(PurchaseError.UnknownFailure)
		end

		return err
	end)
end

return performVIPServerPurchase