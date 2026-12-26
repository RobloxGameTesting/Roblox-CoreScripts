local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local Promise = require(PurchasePrompt.Promise)
local IAPExperience = require(parent.IAPExperience)

local isEconomicRestrictionResponse = IAPExperience.Utility.isEconomicRestrictionResponse
local parseSubscriptionError = require(PurchasePrompt.Utils.parseSubscriptionError)

local function performDeveloperSubscriptionFiatPurchase(player, p: string)
	return player.performSubscriptionPurchase(p, ""):andThen(function(err)
		if isEconomicRestrictionResponse(err) then
			return Promise.reject(err)
		end

		return Promise.resolve(err)
	end, function(value)
		if type(value) == "string" then
			return Promise.reject(parseSubscriptionError(value))
		end
		return Promise.reject(PurchaseError.UnknownFailure)
	end)
end

return performDeveloperSubscriptionFiatPurchase