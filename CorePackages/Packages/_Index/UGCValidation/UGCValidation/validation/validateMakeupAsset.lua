local Package = script.Parent.Parent

local Types = require(Package.util.Types)

local validateTags = require(Package.validation.validateTags)
local validateSingleInstance = require(Package.validation.validateSingleInstance)
local validateDependencies = require(Package.validation.validateDependencies)

local FailureReasonsAccumulator = require(Package.util.FailureReasonsAccumulator)
local getFFlagUGCValidateMakeupCategoryParity = require(Package.flags.getFFlagUGCValidateMakeupCategoryParity)

local function validateMakeupAsset(p)
	local instances = p.instances

	if not getFFlagUGCValidateMakeupCategoryParity() then
		local success, result = validateSingleInstance(instances, p)
		if not success then
			return false, result
		end
	end

	local instance = instances[1]

	local options = {
		skipExistenceCheck = true,
		skipOwnershipCheck = true,
	}
	local success, result = validateDependencies(instance, p, options)
	if not success then
		return false, result
	end

	local failureReasonsAccumulator = FailureReasonsAccumulator.new()

	if not getFFlagUGCValidateMakeupCategoryParity() then
		failureReasonsAccumulator:updateReasons(validateTags(instance, p))
	end

	return failureReasonsAccumulator:getFinalResults()
end

return validateMakeupAsset