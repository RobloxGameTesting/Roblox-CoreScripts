local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent

local IAPExperience = require(parent.IAPExperience)
local parseErrorReasonToEconomicRestriction = IAPExperience.Utility.parseErrorReasonToEconomicRestriction
local EconomicRestrictionsCounter = IAPExperience.Counters.EconomicRestrictionsCounter
local UniversalEconomicRestrictionsCounter = EconomicRestrictionsCounter.UniversalEconomicRestrictionsCounter
local EconomicRestrictionsSurface = EconomicRestrictionsCounter.EconomicRestrictionsSurface
local default = require(parent.LoggingProtocol).default

local BulkPurchaseFailed = require(BulkPurchaseApp.Store.Actions.BulkPurchaseFailed)
local ErrorCodeEnum = require(BulkPurchaseApp.Enums.ErrorCodeEnum)

local function handleEconomicRestrictionError(p, callback)
	local errorReasonToEconomicRestriction = parseErrorReasonToEconomicRestriction(p)
	default:logRobloxTelemetryCounter(UniversalEconomicRestrictionsCounter, 1, {
		surface = EconomicRestrictionsSurface.BulkPurchase,
		failureReason = if errorReasonToEconomicRestriction.violationType
			then tostring(errorReasonToEconomicRestriction.violationType)
			else "null",
	})

	callback(BulkPurchaseFailed(ErrorCodeEnum.EconomicRestriction, {
		failureReason = errorReasonToEconomicRestriction.violationType,
		expirationTimeInMinutes = errorReasonToEconomicRestriction.timeoutMinutes,
	}))
end

return handleEconomicRestrictionError