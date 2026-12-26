local Package = script.Parent.Parent

local Types = require(Package.util.Types)
local Analytics = require(Package.Analytics)
local Constants = require(Package.Constants)

local validateInstanceTree = require(Package.validation.validateInstanceTree)
local validateTags = require(Package.validation.validateTags)
local validateSingleInstance = require(Package.validation.validateSingleInstance)
local validateThumbnailConfiguration = require(Package.validation.validateThumbnailConfiguration)
local validateScaleType = require(Package.validation.validateScaleType)
local validateDependencies = require(Package.validation.validateDependencies)
local ValidatePropertiesSensible = require(Package.validation.ValidatePropertiesSensible)

local RigidOrLayeredAllowed = require(Package.util.RigidOrLayeredAllowed)
local createAccessorySchema = require(Package.util.createAccessorySchema)
local getAttachment = require(Package.util.getAttachment)
local getEditableMeshFromContext = require(Package.util.getEditableMeshFromContext)
local getEditableImageFromContext = require(Package.util.getEditableImageFromContext)

local getEngineFeatureEngineUGCValidatePropertiesSensible = require(Package.flags.getEngineFeatureEngineUGCValidatePropertiesSensible)

local function validateLegacyAccessory(p)
	local instances = p.instances
	local assetTypeEnum = p.assetTypeEnum
	if not RigidOrLayeredAllowed.isRigidAccessoryAllowed(assetTypeEnum) then
		Analytics.reportFailure(
			Analytics.ErrorType.validateLegacyAccessory_AssetTypeNotAllowedAsRigidAccessory,
			nil,
			p
		)

		return false, { string.format(
				"Asset type '%s' is not a rigid accessory category. It can only be used with layered clothing.",
				assetTypeEnum.Name
			) }
	end

	local entry = Constants.ASSET_TYPE_INFO[assetTypeEnum]

	local success, result = validateSingleInstance(instances, p)
	if not success then
		return false, result
	end

	local instance = instances[1]

	local accessorySchema = createAccessorySchema(entry.attachmentNames)

	local success2, result2 = validateInstanceTree(accessorySchema, instance, p)
	if not success2 then
		return false, result2
	end

	if getEngineFeatureEngineUGCValidatePropertiesSensible() then
		local success3, result3 = ValidatePropertiesSensible.validate(instance, p)
		if not success3 then
			return false, result3
		end
	end

	local options = {
		skipExistenceCheck = true,
		skipOwnershipCheck = true,
	}
	local success3, result3 = validateDependencies(instance, p, options)
	if not success3 then
		return false, result3
	end

	local handle = instance:FindFirstChild("Handle")
	local specialMesh = handle:FindFirstChildOfClass("SpecialMesh")
	local state = {
		fullName = specialMesh:GetFullName(),
		fieldName = "MeshId",
		contentId = specialMesh.MeshId,
		context = instance.Name,
	}

	local scale = specialMesh.Scale
	local attachment = getAttachment(handle, entry.attachmentNames)

	assert(entry.bounds[attachment.Name], "Could not find bounds for " .. attachment.Name)

	local flag = true
	local list = {}

	local editableMesh, editableMesh2 = getEditableMeshFromContext(specialMesh, "MeshId", p)
	if not editableMesh then
		if state.contentId then
			return false, { string.format(
					"Failed to load mesh for legacy accessory '%s'. Make sure mesh exists and try again.",
					instance.Name
				) }
		end

		flag = false
		table.insert(list, { string.format(
				"Missing meshId on legacy accessory '%s'. Make sure you are using a valid meshId and try again.\n",
				instance.Name
			) })
	end

	state.editableMesh = editableMesh2

	local state2 = {
		fullName = specialMesh:GetFullName(),
		fieldName = "TextureId",
		contentId = specialMesh.TextureId,
	}

	local editableImage, editableImage2 = getEditableImageFromContext(specialMesh, "TextureId", p)
	if not editableImage then
		return false, { string.format(
				"Failed to load texture for legacy accessory '%s'. Make sure texture exists and try again.",
				instance.Name
			) }
	end

	state2.editableImage = editableImage2

	local success4, list2 = validateTags(instance, p)
	if not success4 then
		table.insert(list, table.concat(list2, "\n"))
		flag = false
	end

	local avatarPartScaleType = handle:FindFirstChild("AvatarPartScaleType")
	if avatarPartScaleType and avatarPartScaleType:IsA("StringValue") then
		local success5, list3 = validateScaleType(avatarPartScaleType, p)
		if not success5 then
			table.insert(list, table.concat(list3, "\n"))
			flag = false
		end
	end

	local success5, list3 = validateThumbnailConfiguration(instance, handle, state, scale, p)
	if not success5 then
		table.insert(list, table.concat(list3, "\n"))
		flag = false
	end

	return flag, list
end

return validateLegacyAccessory