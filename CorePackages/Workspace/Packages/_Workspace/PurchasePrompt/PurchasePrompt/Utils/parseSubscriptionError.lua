local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)

local IAPExperience = require(parent.IAPExperience)
local isErrorReasonPrefixWithEconomicRestrictions = IAPExperience.Utility.isErrorReasonPrefixWithEconomicRestrictions

local function parseSubscriptionError(kind: string)
	if kind == "UserHasSpendLimitSet" then
		return PurchaseError.SubscriptionExceededUserSpendLimit
	elseif kind == "UnsupportedLocale" then
		return PurchaseError.SubscriptionUnsupportedLocale
	elseif kind == "RestrictedUser" then
		return PurchaseError.RestrictedUser
	elseif kind == "PurchasePlatformNotSupported" then
		return PurchaseError.SubscriptionPurchasePlatformNotSupported
	elseif kind == "InvalidSaleLocation" then
		return PurchaseError.SubscriptionInvalidSaleLocation
	elseif kind == "UserAlreadySubscribed" then
		return PurchaseError.AlreadySubscribed
	elseif kind == "ProductNotForSale" then
		return PurchaseError.SubscriptionNotForSale
	elseif kind == "VpcRequired" then
		return PurchaseError.VpcRequired
	elseif kind == "ExceedParentalSpendLimit" then
		return PurchaseError.ExceedParentalSpendLimit
	elseif isErrorReasonPrefixWithEconomicRestrictions(kind) then
		return kind
	end

	return PurchaseError.UnknownFailure
end

return parseSubscriptionError