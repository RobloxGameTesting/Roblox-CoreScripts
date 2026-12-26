local Package = script.Parent.Parent

local PurchaseError = require(Package.Enums.PurchaseError)
local Constants = require(Package.Misc.Constants)
local Promise = require(Package.Promise)
local isGenericChallengeResponse = require(Package.Utils.isGenericChallengeResponse)

local parent = Package.Parent
local IAPExperience = require(parent.IAPExperience)
local isEconomicRestrictionResponse = IAPExperience.Utility.isEconomicRestrictionResponse

local FFlagEnablePriceChangedErrorHandling = require(Package.Flags.FFlagEnablePriceChangedErrorHandling)
local FFlagPurchasePromptHandleEngineGcsChallenges = require(Package.Flags.FFlagPurchasePromptHandleEngineGcsChallenges)

local function performPurchaseV2(player, p, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11)
	return player.performPurchaseV2(
		p,
		p2,
		p3,
		p4,
		p5,
		p6,
		p7,
		p8,
		p9,
		p10,
		p11
	)
		:andThen(function(data)
			if data.purchased or data.reason == "AlreadyOwned" then
				return Promise.resolve(data)
			elseif data.reason == Constants.PurchaseFailureReason.EconomyDisabled then
				return Promise.reject(PurchaseError.PurchaseDisabled)
			elseif data.reason == Constants.PurchaseFailureReason.TwoStepVerificationRequired then
				return Promise.reject(PurchaseError.TwoFactorNeeded)
			elseif data.transactionStatus == 24 then
				return Promise.reject(PurchaseError.TwoFactorNeeded)
			elseif isGenericChallengeResponse(data) then
				return Promise.reject(data)
			elseif isEconomicRestrictionResponse(data) then
				return Promise.reject(data)
			end
			if FFlagEnablePriceChangedErrorHandling and data.reason == Constants.PurchaseFailureReason.PriceChanged then
				return Promise.reject(PurchaseError.PriceChanged)
			end
			return Promise.reject(PurchaseError.UnknownFailure)
		end, function(err)
			return Promise.reject(
				if FFlagPurchasePromptHandleEngineGcsChallenges and err == PurchaseError.ChallengeCancelled then err else PurchaseError.UnknownFailure
			)
		end)
end

return performPurchaseV2