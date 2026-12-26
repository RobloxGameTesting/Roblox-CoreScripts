local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local Promise = require(PurchasePrompt.Promise)

local parseSubscriptionError = require(PurchasePrompt.Utils.parseSubscriptionError)

local function performDeveloperSubscriptionRobuxPurchase(player, p: string, p2: number)
	return player.performDeveloperSubscriptionRobuxPurchase(p, p2):andThen(function()
		return Promise.resolve()
	end, function(value)
		if type(value) == "string" then
			return Promise.reject(parseSubscriptionError(value))
		end
		return Promise.reject(PurchaseError.UnknownFailure)
	end)
end

return performDeveloperSubscriptionRobuxPurchase