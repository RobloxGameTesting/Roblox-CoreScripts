local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent
local t = require(parent.t)

local FailureReason = require(CurrencyTransfers.Enums.FailureReason)

local GetFFlagEnableLimitHit2SVUpsell = require(CurrencyTransfers.Flags.GetFFlagEnableLimitHit2SVUpsell)

local ErrorTransferModel = {}

function ErrorTransferModel.new(p)
	assert(ErrorTransferModel.isValid(p))

	ErrorTransferModel.__index = ErrorTransferModel

	setmetatable(p, ErrorTransferModel)

	return p
end

function ErrorTransferModel.mock(options)
	options = options or {}

	local errorTransferModel = ErrorTransferModel.new({
		failureReason = options.failureReason,
		errorMessage = options.errorMessage or "",
		ampRecourseActions = options.ampRecourseActions,
		ampFeatureCheck = options.ampFeatureCheck,
	})

	return errorTransferModel
end

function ErrorTransferModel.format(data)
	local failureReason = data.FailureReason or data.failureReason
	local errorMessage = data.ErrorMessage or data.errorMessage or ""
	local ampRecourseActions = data.AmpRecourseActions or data.ampRecourseActions
	local ampFeatureCheck = data.AmpFeatureCheck or data.ampFeatureCheck

	local isEligibleForElevatedLimitUpsell
	if GetFFlagEnableLimitHit2SVUpsell() then
		if data.IsEligibleForElevatedLimitUpsell ~= nil then
			isEligibleForElevatedLimitUpsell = data.IsEligibleForElevatedLimitUpsell
		elseif data.isEligibleForElevatedLimitUpsell ~= nil then
			isEligibleForElevatedLimitUpsell = data.isEligibleForElevatedLimitUpsell
		end
	end

	local failureReason2 = FailureReason.fromValue(failureReason)

	local errorTransferModel = ErrorTransferModel.new({
		failureReason = failureReason2,
		errorMessage = errorMessage,
		ampRecourseActions = ampRecourseActions,
		ampFeatureCheck = ampFeatureCheck,
		isEligibleForElevatedLimitUpsell = isEligibleForElevatedLimitUpsell,
	})

	return errorTransferModel
end

ErrorTransferModel.isValid = t.strictInterface({
	failureReason = t.optional(t.string),
	errorMessage = t.string,
	ampRecourseActions = t.optional(t.array(t.string)),
	ampFeatureCheck = t.optional(t.string),
	isEligibleForElevatedLimitUpsell = t.optional(t.boolean),
})

return ErrorTransferModel