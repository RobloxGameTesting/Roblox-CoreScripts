local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent

local Analytics = require(Package.Analytics)

local util = Package.util
local FailureReasonsAccumulator = require(util.FailureReasonsAccumulator)
local Types = require(util.Types)

local getFIntUGCValidateMaxHSRDataLen = require(Package.flags.getFIntUGCValidateMaxHSRDataLen)

local getEngineFeatureEngineUGCValidatePropertiesSensible = require(Package.flags.getEngineFeatureEngineUGCValidatePropertiesSensible)

local ValidatePropertiesSensible = {}

local byClassName

local function createPropertyLengthRestrictions() -- 1 equivalent call inferred from this helper
	if byClassName then
		return
	end

	byClassName = {
		HiddenSurfaceRemovalAsset = { HSRData = getFIntUGCValidateMaxHSRDataLen() },
	}
end

function ValidatePropertiesSensible.resetPropertyLengthRestrictions()
	byClassName = nil
end

local function validateIndividual(descendant)
	local success, list = UGCValidationService:ValidatePropertiesSensible(
		descendant,
		byClassName[descendant.ClassName]
	)

	if not success then
		return false, { string.format(
				"%s %s has invalid properties: %s. These properties may be numeric values with NaNs or Infs, or strings/BinaryStrings longer than the max number of characters.",
				descendant.ClassName,
				descendant:GetFullName(),
				table.concat(list, ", ")
			) }
	end

	return true
end

function ValidatePropertiesSensible.validate(descendant, p)
	if not getEngineFeatureEngineUGCValidatePropertiesSensible() then
		return true
	end

	local now = tick()
	createPropertyLengthRestrictions() -- inferred equivalent call

	local failureReasonsAccumulator = FailureReasonsAccumulator.new()

	local descendants = descendant:GetDescendants()
	table.insert(descendants, descendant)

	for _, descendant2 in descendants do
		failureReasonsAccumulator:updateReasons(validateIndividual(descendant2))
	end

	if not failureReasonsAccumulator:getFinalResults() then
		Analytics.reportFailure(
			Analytics.ErrorType.validatePropertiesSensible_IncorrectPropertiesFound,
			nil,
			p
		)
	end

	Analytics.recordScriptTime(script.Name, now, p)
	return failureReasonsAccumulator:getFinalResults()
end

return ValidatePropertiesSensible