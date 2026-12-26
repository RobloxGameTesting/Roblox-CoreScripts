local Package = script.Parent.Parent

local Types = require(Package.util.Types)
local Analytics = require(Package.Analytics)
local Constants = require(Package.Constants)

local validateLCCageQuality = require(Package.validation.validateLCCageQuality)
local validateInstanceTree = require(Package.validation.validateInstanceTree)
local validateTags = require(Package.validation.validateTags)
local validateSingleInstance = require(Package.validation.validateSingleInstance)
local ValidateMeshSizeProperty = require(Package.validation.ValidateMeshSizeProperty)
local ValidatePropertiesSensible = require(Package.validation.ValidatePropertiesSensible)
local validateDependencies = require(Package.validation.validateDependencies)
local validateSkinningTransfer = require(Package.validation.validateSkinningTransfer)

local RigidOrLayeredAllowed = require(Package.util.RigidOrLayeredAllowed)
local createLayeredClothingSchema = require(Package.util.createLayeredClothingSchema)
local createEyebrowEyelashSchema = require(Package.util.createEyebrowEyelashSchema)
local getMeshSize = require(Package.util.getMeshSize)
local getEditableMeshFromContext = require(Package.util.getEditableMeshFromContext)
local getEditableImageFromContext = require(Package.util.getEditableImageFromContext)
local getExpectedPartSize = require(Package.util.getExpectedPartSize)
local pcallDeferred = require(Package.util.pcallDeferred)

local getFIntUGCValidationLCHandleScaleOffsetMaximum = require(Package.flags.getFIntUGCValidationLCHandleScaleOffsetMaximum)

local getEngineFeatureEngineUGCValidatePropertiesSensible = require(Package.flags.getEngineFeatureEngineUGCValidatePropertiesSensible)

local getFFlagUGCValidateEyebrowEyelashThumbnailSchema = require(Package.flags.getFFlagUGCValidateEyebrowEyelashThumbnailSchema)

local ValidateMeshPartOnlySkinnedToR15 = require(Package.validation.ValidateMeshPartOnlySkinnedToR15)

local getEngineFeatureEngineUGCValidationConsolidateAccessorySkinning = require(Package.flags.getEngineFeatureEngineUGCValidationConsolidateAccessorySkinning)

local function validateLayeredClothingAccessory(p)
	local instances = p.instances
	local assetTypeEnum = p.assetTypeEnum
	if not RigidOrLayeredAllowed.isLayeredClothingAllowed(assetTypeEnum) then
		Analytics.reportFailure(
			Analytics.ErrorType.validateLayeredClothingAccessory_AssetTypeNotAllowedAsLayeredClothing,
			nil,
			p
		)

		return false, { string.format(
				"Asset type '%s' is not a layered clothing category. It can only be used with rigid accessories.",
				assetTypeEnum.Name
			) }
	end

	local entry = Constants.ASSET_TYPE_INFO[assetTypeEnum]

	local success, result = validateSingleInstance(instances, p)
	if not success then
		return false, result
	end

	local instance = instances[1]

	local isEyebrowAccessory
	if getFFlagUGCValidateEyebrowEyelashThumbnailSchema() then
		isEyebrowAccessory = assetTypeEnum == Enum.AssetType.EyebrowAccessory
			or assetTypeEnum == Enum.AssetType.EyelashAccessory
	else
		isEyebrowAccessory = false
	end

	local schema
	if isEyebrowAccessory then
		schema = createEyebrowEyelashSchema(entry.attachmentNames)
	else
		schema = createLayeredClothingSchema(entry.attachmentNames)
	end

	local success2, result2 = validateInstanceTree(schema, instance, p)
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

	local flag = true
	local result4 = {}

	local handle = instance:FindFirstChild("Handle")
	local state = {
		fullName = handle:GetFullName(),
		fieldName = "MeshId",
		contentId = handle.MeshId,
		context = instance.Name,
	}

	if state.contentId ~= nil then local _contentId = state.contentId end
	local editableMesh, editableMesh2 = getEditableMeshFromContext(handle, "MeshId", p)
	if not editableMesh then
		if state.contentId then
			Analytics.reportFailure(
				Analytics.ErrorType.validateLayeredClothingAccessory_FailedToLoadMesh,
				nil,
				p
			)

			return false, { string.format(
					"Failed to load mesh for layered clothing accessory '%s'. Make sure mesh exists and try again.",
					instance.Name
				) }
		end

		Analytics.reportFailure(
			Analytics.ErrorType.validateLayeredClothingAccessory_NoMeshId,
			nil,
			p
		)
		flag = false
		table.insert(result4, { string.format(
				"Missing meshId on layered clothing accessory '%s'. Make sure you are using a valid meshId and try again.\n",
				instance.Name
			) })
	end

	state.editableMesh = editableMesh2

	local textureID = handle.TextureID
	local state2 = {
		fullName = handle:GetFullName(),
		fieldName = "TextureID",
		contentId = textureID,
	}

	if textureID ~= "" then
		local editableImage, editableImage2 = getEditableImageFromContext(handle, "TextureID", p)
		if not editableImage then
			return false, { string.format(
					"Failed to load texture for layered clothing accessory '%s'. Make sure texture exists and try again.",
					instance.Name
				) }
		end

		state2.editableImage = editableImage2
	end

	local success4, result5 = pcallDeferred(function()
		return getMeshSize(state)
	end, p)

	if not success4 then
		Analytics.reportFailure(
			Analytics.ErrorType.validateLayeredClothingAccessory_FailedToLoadMesh,
			nil,
			p
		)

		return false, { string.format(
				"Failed to load mesh for layered clothing accessory '%s'. Make sure mesh exists and try again.",
				instance.Name
			) }
	end

	local vector = getExpectedPartSize(handle, p) / result5

	if not vector:FuzzyEq(Vector3.one, getFIntUGCValidationLCHandleScaleOffsetMaximum() / 1000) then
		Analytics.reportFailure(
			Analytics.ErrorType.validateLayeredClothingAccessory_HandleIsScaled,
			nil,
			p
		)

		table.insert(
			result4,
			string.format(
				"%s has been scaled, but mesh parts with wrap layers do not support scaling. You need to change the Size property to match the MeshSize property.",
				handle.Name
			)
		)

		flag = false
	end

	local success5, list = validateTags(instance, p)
	if not success5 then
		table.insert(result4, table.concat(list, "\n"))
		flag = false
	end

	local wrapLayer = handle:FindFirstChildOfClass("WrapLayer")

	if wrapLayer == nil then
		Analytics.reportFailure(
			Analytics.ErrorType.validateLayeredClothingAccessory_NoWrapLayer,
			nil,
			p
		)
		table.insert(
			result4,
			string.format(
				"Missing WrapLayer on layered clothing accessory %s. You need to create a child WrapLayer and try again.",
				instance.Name
			)
		)

		flag = false
	end

	local success6, list2 = ValidateMeshSizeProperty.validateSingleMeshPart(handle, p)
	if not success6 then
		table.insert(result4, table.concat(list2, "\n"))
		flag = false
	end

	local success7, result6 = validateLCCageQuality(instance, state, p)
	if not success7 then
		for _, v in result6 do
			table.insert(result4, v)
		end
		flag = false
	end

	if not getEngineFeatureEngineUGCValidationConsolidateAccessorySkinning() then
		local success8, list3 = validateSkinningTransfer(handle, p)
		if not success8 then
			table.insert(result4, table.concat(list3, "\n"))
			flag = false
		end

		if not Constants.SkinningTransferRequiredTypes[assetTypeEnum] then
			local success9, list4 = ValidateMeshPartOnlySkinnedToR15.validateMeshPart(handle, p)
			if not success9 then
				table.insert(result4, table.concat(list4, "\n"))
				flag = false
			end
		end
	end

	return flag, result4
end

return validateLayeredClothingAccessory