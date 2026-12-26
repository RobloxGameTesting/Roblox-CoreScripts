local parent = script.Parent.Parent

local util = parent.util
local Types = require(util.Types)
local createEmoteSchema = require(util.createEmoteSchema)
local FailureReasonsAccumulator = require(util.FailureReasonsAccumulator)
local validation = parent.validation
local validateSingleInstance = require(validation.validateSingleInstance)
local validateInstanceTree = require(validation.validateInstanceTree)
local validateTags = require(validation.validateTags)
local validateDependencies = require(validation.validateDependencies)
local ValidatePropertiesSensible = require(validation.ValidatePropertiesSensible)

local getEngineFeatureEngineUGCValidatePropertiesSensible = require(parent.flags.getEngineFeatureEngineUGCValidatePropertiesSensible)

local ValidateEmoteAnimation = {}

function ValidateEmoteAnimation.validateStructure(p)
	local success, result = validateSingleInstance(p.instances or {}, p)
	if not success then
		return false, result
	end

	local instances = p.instances
	local instance = instances[1]

	local success2, result2 = validateInstanceTree(createEmoteSchema(), instance, p)
	if not success2 then
		return false, result2
	end

	return true, nil, instance
end

function ValidateEmoteAnimation.validate(value)
	local success, v, v2 = ValidateEmoteAnimation.validateStructure(value)
	if not success then
		return false, v
	end

	if getEngineFeatureEngineUGCValidatePropertiesSensible() then
		local success2, result = ValidatePropertiesSensible.validate(v2, value)
		if not success2 then
			return false, result
		end
	end

	local options = {
		skipExistenceCheck = true,
		skipOwnershipCheck = true,
	}
	local success2, result = validateDependencies(v2, value, options)
	if not success2 then
		return false, result
	end

	local failureReasonsAccumulator = FailureReasonsAccumulator.new()
	failureReasonsAccumulator:updateReasons(validateTags(v2, value))

	return failureReasonsAccumulator:getFinalResults()
end

return ValidateEmoteAnimation