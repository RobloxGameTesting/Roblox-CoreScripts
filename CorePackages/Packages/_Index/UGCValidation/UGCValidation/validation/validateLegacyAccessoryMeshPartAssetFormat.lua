local Package = script.Parent.Parent

local Types = require(Package.util.Types)

local createLegacyAccessoryMeshPartAssetFormatSchema = require(Package.util.createLegacyAccessoryMeshPartAssetFormatSchema)

local validateSingleInstance = require(Package.validation.validateSingleInstance)
local validateInstanceTree = require(Package.validation.validateInstanceTree)

local validateLegacyAccessoryMeshPartAssetFormatMatch = require(Package.validation.validateLegacyAccessoryMeshPartAssetFormatMatch)
local ValidatePropertiesSensible = require(Package.validation.ValidatePropertiesSensible)

local getEngineFeatureEngineUGCValidatePropertiesSensible = require(Package.flags.getEngineFeatureEngineUGCValidatePropertiesSensible)

local function validateLegacyAccessoryMeshPartAssetFormat(instance, p)
	assert(p.instances ~= nil, "instances required in validationContext for validateLegacyAccessoryMeshPartAssetFormat")

	local instances = p.instances

	local success, result = validateSingleInstance(instances, p)
	if not success then
		return false, result
	end

	local instance2 = instances[1]

	local handle = instance:FindFirstChild("Handle")

	local attachment = handle:FindFirstChildOfClass("Attachment")
	local legacyAccessoryMeshPartAssetFormatSchema = createLegacyAccessoryMeshPartAssetFormatSchema(attachment.Name)

	local success2, result2 = validateInstanceTree(legacyAccessoryMeshPartAssetFormatSchema, instance2, p)
	if not success2 then
		return false, result2
	end

	if getEngineFeatureEngineUGCValidatePropertiesSensible() then
		local success3, result3 = ValidatePropertiesSensible.validate(instance2, p)
		if not success3 then
			return false, result3
		end
	end

	local success3, result3 = validateLegacyAccessoryMeshPartAssetFormatMatch(
		instance2,
		instance,
		p
	)
	if not success3 then
		return false, result3
	end

	return true
end

return validateLegacyAccessoryMeshPartAssetFormat