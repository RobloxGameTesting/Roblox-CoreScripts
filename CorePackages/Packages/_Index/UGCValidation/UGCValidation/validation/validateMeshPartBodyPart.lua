local Package = script.Parent.Parent

local Analytics = require(Package.Analytics)

local validateDependencies = require(Package.validation.validateDependencies)
local validateDescendantMeshMetrics = require(Package.validation.validateDescendantMeshMetrics)
local validateTags = require(Package.validation.validateTags)
local ValidatePropertiesSensible = require(Package.validation.ValidatePropertiesSensible)

local validateWithSchema = require(Package.util.validateWithSchema)
local FailureReasonsAccumulator = require(Package.util.FailureReasonsAccumulator)
local ValidateMeshPartOnlySkinnedToR15 = require(Package.validation.ValidateMeshPartOnlySkinnedToR15)

local getEngineFeatureEngineUGCValidatePropertiesSensible = require(Package.flags.getEngineFeatureEngineUGCValidatePropertiesSensible)
local getFFlagUGCValidationEnableR15plusSkinning = require(Package.flags.getFFlagUGCValidationEnableR15plusSkinning)

local resetPhysicsData = require(Package.util.resetPhysicsData)
local Types = require(Package.util.Types)

local function validateMeshPartBodyPart(part, p, p2)
	local assetTypeEnum = p2.assetTypeEnum

	local result = validateWithSchema(p, part, p2)
	if not result.success then
		Analytics.reportFailure(Analytics.ErrorType.validateMeshPartBodyPart_ValidateWithSchema, nil, p2)

		return false, {
			string.format("Body part '%s' does not follow R15 schema. The specific issues are: ", part.Name),
			result.message,
		}
	end

	local options = {
		skipExistenceCheck = true,
		skipOwnershipCheck = true,
	}
	local v, v2 = validateDependencies(part, p2, options)
	if not v then
		return v, v2
	end

	local success, result2 = resetPhysicsData({ part }, p2)
	if not success then
		return false, { result2 }
	end

	if getEngineFeatureEngineUGCValidatePropertiesSensible() then
		local success2, result3 = ValidatePropertiesSensible.validate(part, p2)
		if not success2 then
			return false, result3
		end
	end

	local failureReasonsAccumulator = FailureReasonsAccumulator.new()

	failureReasonsAccumulator:updateReasons(validateDescendantMeshMetrics(part, p2))

	failureReasonsAccumulator:updateReasons(validateTags(part, p2))

	if not getFFlagUGCValidationEnableR15plusSkinning() and assetTypeEnum ~= Enum.AssetType.DynamicHead then
		failureReasonsAccumulator:updateReasons(
			ValidateMeshPartOnlySkinnedToR15.validateBodyParts(part, p2)
		)
	end

	return failureReasonsAccumulator:getFinalResults()
end

return validateMeshPartBodyPart