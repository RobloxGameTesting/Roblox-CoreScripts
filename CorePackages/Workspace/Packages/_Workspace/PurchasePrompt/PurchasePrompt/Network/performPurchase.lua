local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")

local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local Constants = require(PurchasePrompt.Misc.Constants)
local Promise = require(PurchasePrompt.Promise)
local isGenericChallengeResponse = require(PurchasePrompt.Utils.isGenericChallengeResponse)

local parent = PurchasePrompt.Parent
local IAPExperience = require(parent.IAPExperience)
local isEconomicRestrictionResponse = IAPExperience.Utility.isEconomicRestrictionResponse

local SharedFlags = require(parent.SharedFlags)

local FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow = SharedFlags.FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow

local EngineFeatureEnablePurchasePayload = SharedFlags.EngineFeatureEnablePurchasePayload

local FFlagEnablePriceChangedErrorHandling = require(PurchasePrompt.Flags.FFlagEnablePriceChangedErrorHandling)
local FFlagPurchasePromptHandleEngineGcsChallenges = require(PurchasePrompt.Flags.FFlagPurchasePromptHandleEngineGcsChallenges)

local function performPurchase(player, p, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12)
	return player.performPurchase(
		p,
		p2,
		p3,
		p4,
		p5,
		p6,
		p7,
		p8,
		p9,
		if FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow then p10 else nil,
		if EngineFeatureEnablePurchasePayload then p11 else nil,
		p12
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

return performPurchase