local SerializationService = game:GetService("SerializationService")
local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFFlagUGCValidateSerializedAssetSizeBounded = require(Package.flags.getFFlagUGCValidateSerializedAssetSizeBounded)

local getEngineFeatureEngineUGCValidateSerializeExcludeCollisionPhysics = require(Package.flags.getEngineFeatureEngineUGCValidateSerializeExcludeCollisionPhysics)

local getFIntUGCValidateMaxSerializedAssetSizeBytesDefault = require(Package.flags.getFIntUGCValidateMaxSerializedAssetSizeBytesDefault)

local getFIntUGCValidateMaxSerializedAssetSizeBytesTorsoAndLimbs = require(Package.flags.getFIntUGCValidateMaxSerializedAssetSizeBytesTorsoAndLimbs)

local getFIntUGCValidateMaxSerializedAssetSizeBytesDynamicHead = require(Package.flags.getFIntUGCValidateMaxSerializedAssetSizeBytesDynamicHead)

local getFIntUGCValidateMaxSerializedAssetSizeBytesLayeredClothing = require(Package.flags.getFIntUGCValidateMaxSerializedAssetSizeBytesLayeredClothing)

local getFIntUGCValidateMaxSerializedAssetSizeBytesRigidAccessory = require(Package.flags.getFIntUGCValidateMaxSerializedAssetSizeBytesRigidAccessory)

local SerializedAssetSizeBounded = {}

local dict = {
	[ValidationEnums.UploadCategory.TORSO_AND_LIMBS] = getFIntUGCValidateMaxSerializedAssetSizeBytesTorsoAndLimbs,
	[ValidationEnums.UploadCategory.DYNAMIC_HEAD] = getFIntUGCValidateMaxSerializedAssetSizeBytesDynamicHead,
	[ValidationEnums.UploadCategory.LAYERED_CLOTHING] = getFIntUGCValidateMaxSerializedAssetSizeBytesLayeredClothing,
	[ValidationEnums.UploadCategory.EYEBROW_EYELASH] = getFIntUGCValidateMaxSerializedAssetSizeBytesLayeredClothing,
	[ValidationEnums.UploadCategory.RIGID_ACCESSORY] = getFIntUGCValidateMaxSerializedAssetSizeBytesRigidAccessory,
}

SerializedAssetSizeBounded.categories = Constants.AllAssetUploadCategories

SerializedAssetSizeBounded.requiredData = {
	ValidationEnums.SharedDataMember.entrypointInput,
	ValidationEnums.SharedDataMember.uploadCategory,
	ValidationEnums.SharedDataMember.consumerConfig,
}

SerializedAssetSizeBounded.fflag = getFFlagUGCValidateSerializedAssetSizeBounded

function SerializedAssetSizeBounded.run(call, data)
	if data.consumerConfig.consumerEnv ~= ValidationEnums.ConsumerEnv.Backend then
		return
	end

	local sizeBytes
	if getEngineFeatureEngineUGCValidateSerializeExcludeCollisionPhysics() then
		sizeBytes = UGCValidationService:GetSerializedSizeExcludingCollisionAsync(data.entrypointInput)
	else
		sizeBytes = buffer.len(SerializationService:SerializeInstancesAsync(data.entrypointInput))
	end

	local maxSizeBytes = (dict[data.uploadCategory] or getFIntUGCValidateMaxSerializedAssetSizeBytesDefault)()

	if maxSizeBytes < sizeBytes then
		call:fail(ErrorSourceStrings.Keys.SerializedAssetTooLarge, {
			sizeBytes = tostring(sizeBytes),
			maxSizeBytes = tostring(maxSizeBytes),
		})
	end
end

return SerializedAssetSizeBounded