local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getEngineFeatureEngineUGCValidatePropertiesSensible = require(Package.flags.getEngineFeatureEngineUGCValidatePropertiesSensible)
local getFIntUGCValidateMaxHSRDataLen = require(Package.flags.getFIntUGCValidateMaxHSRDataLen)
local getFFlagUGCValidateWrapDataCaps = require(Package.flags.getFFlagUGCValidateWrapDataCaps)
local getFIntUGCValidateMaxHSRMeshIdDataLen = require(Package.flags.getFIntUGCValidateMaxHSRMeshIdDataLen)
local getFFlagUGCValidateDisallowAeroMeshData = require(Package.flags.getFFlagUGCValidateDisallowAeroMeshData)
local getFFlagUGCValidateTemporaryIdsBackendOnly = require(Package.flags.getFFlagUGCValidateTemporaryIdsBackendOnly)

local describeProblematicProperties = require(script.Parent.describeProblematicProperties)

local list = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
}
local getFFlagUGCValidateMakeupCategoryParity = require(Package.flags.getFFlagUGCValidateMakeupCategoryParity)

local PropertiesSensible = {}

if getFFlagUGCValidateMakeupCategoryParity() then
	PropertiesSensible.categories = Constants.AllAssetUploadCategories
else
	PropertiesSensible.categories = Constants.AllAssetUploadCategoriesIncludingMakeup
end
PropertiesSensible.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.hsrAssets,
	ValidationEnums.SharedDataMember.consumerConfig,
	ValidationEnums.SharedDataMember.uploadCategory,
}
PropertiesSensible.expectedFailures = {}

local function walkInstanceTree(call, descendant, byClassName)
	local descendants = descendant:GetDescendants()
	table.insert(descendants, descendant)

	for _, descendant2 in descendants do
		local entry = byClassName[descendant2.ClassName]
		local success, result = UGCValidationService:ValidatePropertiesSensible(
			descendant2,
			entry
		)

		if not success then
			call:fail(ErrorSourceStrings.Keys.PropertiesNotSensible, {
				ClassName = descendant2.ClassName,
				InstancePath = descendant2:GetFullName(),
				ProblematicProperties = describeProblematicProperties(result, entry),
			})
		end
	end
end

function PropertiesSensible.run(object, data)
	if not getEngineFeatureEngineUGCValidatePropertiesSensible() then
		return
	end

	local v = {
		HiddenSurfaceRemovalAsset = { HSRData = getFIntUGCValidateMaxHSRDataLen() },
	}

	if getFFlagUGCValidateDisallowAeroMeshData() then
		v.MeshPart = { AeroMeshData = 0 }
	end
	if getFFlagUGCValidateWrapDataCaps() then
		local consumerEnv = data.consumerConfig.consumerEnv
		local isBackend = consumerEnv == ValidationEnums.ConsumerEnv.Backend

		local hasIndex = (if getFFlagUGCValidateTemporaryIdsBackendOnly() then consumerEnv == ValidationEnums.ConsumerEnv.Backend else consumerEnv ~= ValidationEnums.ConsumerEnv.IEC)
			and table.find(list, data.uploadCategory) ~= nil

		local wrapTarget = { HSRMeshIdData = getFIntUGCValidateMaxHSRMeshIdDataLen() }
		local wrapLayer = { HSRMeshIdData = getFIntUGCValidateMaxHSRMeshIdDataLen() }

		if isBackend then
			wrapTarget.HSRData = 0
			wrapLayer.HSRData = 0
		end
		if hasIndex then
			wrapTarget.TemporaryCageMeshId = 0
			wrapLayer.TemporaryCageMeshId = 0
			wrapLayer.TemporaryReferenceId = 0
		end

		v.WrapTarget = wrapTarget
		v.WrapLayer = wrapLayer
	end

	walkInstanceTree(object, data.rootInstance, v)

	for _, hsrAsset in data.hsrAssets do
		for _, instance in hsrAsset do
			walkInstanceTree(object, instance, v)
		end
	end
end

return PropertiesSensible