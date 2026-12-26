local Package = script.Parent.Parent

local validateSingleInstance = require(Package.validation.validateSingleInstance)
local validateMeshPartBodyPart = require(Package.validation.validateMeshPartBodyPart)
local validateDynamicHeadData = require(Package.validation.validateDynamicHeadData)

local Types = require(Package.util.Types)
local createDynamicHeadMeshPartSchema = require(Package.util.createDynamicHeadMeshPartSchema)

local function validateDynamicHeadMeshPartFormat(value)
	assert(value.instances ~= nil, "instances required in validationContext for validateDynamicHeadMeshPartFormat")

	local instances = value.instances

	local v, v2 = validateSingleInstance(instances, value)
	if not v then
		return v, v2
	end

	local instance = instances[1]

	local success, result = validateMeshPartBodyPart(instance, createDynamicHeadMeshPartSchema(value), value)

	if not success then
		return false, result
	end

	return validateDynamicHeadData(instance, value)
end

return validateDynamicHeadMeshPartFormat