local Package = script.Parent.Parent

local Types = require(Package.util.Types)
local Analytics = require(Package.Analytics)
local Constants = require(Package.Constants)

local validateInstanceTree = require(Package.validation.validateInstanceTree)
local validateTags = require(Package.validation.validateTags)
local validateSingleInstance = require(Package.validation.validateSingleInstance)
local ValidateMeshSizeProperty = require(Package.validation.ValidateMeshSizeProperty)
local ValidatePropertiesSensible = require(Package.validation.ValidatePropertiesSensible)
local validateDependencies = require(Package.validation.validateDependencies)

local createMeshPartAccessorySchema = require(Package.util.createMeshPartAccessorySchema)
local getAttachment = require(Package.util.getAttachment)
local getMeshSize = require(Package.util.getMeshSize)
local FailureReasonsAccumulator = require(Package.util.FailureReasonsAccumulator)
local getEditableMeshFromContext = require(Package.util.getEditableMeshFromContext)
local getEditableImageFromContext = require(Package.util.getEditableImageFromContext)
local pcallDeferred = require(Package.util.pcallDeferred)
local RigidOrLayeredAllowed = require(Package.util.RigidOrLayeredAllowed)

local getEngineFeatureEngineUGCValidatePropertiesSensible = require(Package.flags.getEngineFeatureEngineUGCValidatePropertiesSensible)

local function validateMeshPartAccessory(part)
	assert(part.assetTypeEnum ~= nil, "assetTypeEnum required in validationContext for validateMeshPartAccessory")

	local instances = part.instances
	local assetTypeEnum = part.assetTypeEnum
	if not RigidOrLayeredAllowed.isRigidAccessoryAllowed(assetTypeEnum) then
		Analytics.reportFailure(
			Analytics.ErrorType.validateLegacyAccessory_AssetTypeNotAllowedAsRigidAccessory,
			nil,
			part
		)

		return false, { string.format(
				"Asset type '%s' is not a rigid accessory category. It can only be used with layered clothing.",
				assetTypeEnum.Name
			) }
	end

	local entry = Constants.ASSET_TYPE_INFO[assetTypeEnum]

	local success, result = validateSingleInstance(instances, part)
	if not success then
		return false, result
	end

	local instance = instances[1]

	local meshPartAccessorySchema = createMeshPartAccessorySchema(entry.attachmentNames)

	local success2, result2 = validateInstanceTree(meshPartAccessorySchema, instance, part)
	if not success2 then
		return false, result2
	end

	if getEngineFeatureEngineUGCValidatePropertiesSensible() then
		local success3, result3 = ValidatePropertiesSensible.validate(instance, part)
		if not success3 then
			return false, result3
		end
	end

	local options = {
		skipExistenceCheck = true,
		skipOwnershipCheck = true,
	}
	local success3, result3 = validateDependencies(instance, part, options)
	if not success3 then
		return false, result3
	end

	local handle = instance:FindFirstChild("Handle")
	local state = {
		fullName = handle:GetFullName(),
		fieldName = "MeshId",
		contentId = handle.MeshId,
		context = instance.Name,
	}

	local failureReasonsAccumulator = FailureReasonsAccumulator.new()

	if handle.DoubleSided then
		failureReasonsAccumulator:updateReasons(false, { string.format(
				"MeshPart '%s' is double-sided. Double-sided meshes are not allowed in rigid accessories.",
				handle:GetFullName()
			) })
		Analytics.reportFailure(Analytics.ErrorType.validateMeshPartAccessory_DoubleSided, nil, part)
	end

	local editableMesh, editableMesh2 = getEditableMeshFromContext(handle, "MeshId", part)
	if not editableMesh then
		if state.contentId then
			Analytics.reportFailure(
				Analytics.ErrorType.validateMeshPartAccessory_FailedToLoadMesh,
				nil,
				part
			)

			return false, { string.format(
					"Failed to load mesh for accessory '%s'. Make sure mesh exists and try again.",
					instance.Name
				) }
		end

		Analytics.reportFailure(Analytics.ErrorType.validateMeshPartAccessory_NoMeshId, nil, part)
		failureReasonsAccumulator:updateReasons(false, { string.format(
				"Accessory MeshPart '%s' must contain a valid meshId. Make sure the mesh referred to by the meshId exists and try again.",
				handle:GetFullName()
			) })
	end

	state.editableMesh = editableMesh2

	local textureID = handle.TextureID
	local state2 = {
		fullName = handle:GetFullName(),
		fieldName = "TextureID",
		contentId = textureID,
	}

	local _, editableImage = getEditableImageFromContext(handle, "TextureID", part)
	state2.editableImage = editableImage

	local result4 = pcallDeferred(function()
		return getMeshSize(state)
	end, part)

	if not result4 then
		Analytics.reportFailure(Analytics.ErrorType.validateMeshPartAccessory_FailedToLoadMesh, nil, part)

		return false, { string.format(
				"Failed to load mesh for accessory '%s'. Make sure mesh exists and try again.",
				instance.Name
			) }
	end

	local attachment = getAttachment(handle, entry.attachmentNames)
	assert(attachment)

	assert(entry.bounds[attachment.Name], "Could not find bounds for " .. attachment.Name)

	failureReasonsAccumulator:updateReasons(validateTags(instance, part))
	failureReasonsAccumulator:updateReasons(ValidateMeshSizeProperty.validateSingleMeshPart(handle, part))

	return failureReasonsAccumulator:getFinalResults()
end

return validateMeshPartAccessory