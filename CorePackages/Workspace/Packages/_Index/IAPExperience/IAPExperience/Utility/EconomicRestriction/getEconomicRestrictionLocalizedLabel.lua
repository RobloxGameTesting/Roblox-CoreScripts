local IAPExperience = script:FindFirstAncestor("IAPExperience")
local EconomicRestrictionsViolationType = require(IAPExperience.Enums.EconomicRestrictionsViolationType)

local logger = require(IAPExperience.Utility.logger)

return function(data, violationType)
	if violationType == EconomicRestrictionsViolationType.Chargeback then
		return data.chargebackViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.AbuseOfAffiliateSystem then
		return data.fraudAbuseOfAffiliateSystemViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.AttemptedUnauthorizedPaymentMethodUse then
		return data.fraudAttemptedUnauthorizedPaymentMethodUseViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.PaymentAuthorizationAttempt then
		return data.fraudPaymentAbuseViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.RepeatedRefundRequests then
		return data.fraudRepeatedRefundRequestsViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.SuspiciousAccountPatterns then
		return data.fraudSuspiciousAccountPatternsViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.SuspiciousRefundRequests then
		return data.fraudSuspiciousRefundRequestsViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.UnauthorizedPurchase then
		return data.fraudUnauthorizedPurchaseViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.UseOfUnauthorizedOffPlatformTransactions then
		return data.fraudUseOfUnauthorizedOffPlatformTransactionsViolationLabel
	elseif violationType == EconomicRestrictionsViolationType.VirtualEconomyAbuse then
		return data.fraudVirtualEconomyAbuseViolationLabel
	end

	logger.error({
		message = "Invalid violation type",
		violationType = violationType,
	})

	return ""
end