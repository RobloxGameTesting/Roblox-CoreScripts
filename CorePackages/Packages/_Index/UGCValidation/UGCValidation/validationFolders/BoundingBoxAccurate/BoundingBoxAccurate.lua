local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local bodyAssetMasksRenderer = require(Package.util.bodyAssetMasksRenderer)
local AccurateBoundingBoxRasterUtil = require(Package.util.AccurateBoundingBoxRasterUtil)

local BoundingBoxAccurate = {
	categories = {
		ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
		ValidationEnums.UploadCategory.DYNAMIC_HEAD,
	},

	requiredData = {
		ValidationEnums.SharedDataMember.rootInstance,
		ValidationEnums.SharedDataMember.renderMeshesData,
	},

	expectedFailures = {},
}
local function getAssetTypeFromUploadEnum(p) -- 1 equivalent call inferred from this helper
	if p.uploadEnum and p.uploadEnum.assetType then
		return p.uploadEnum.assetType
	end
	return nil
end

local function buildEditableMeshesFromSharedData(p)
	local editableMeshesFromSharedData = {}
	for childName, v in p.renderMeshesData do
		local rootInstance = p.rootInstance:FindFirstChild(childName, true)
		if not rootInstance and p.rootInstance.Name == childName then
			rootInstance = p.rootInstance
		end

		if rootInstance and v.editable then
			editableMeshesFromSharedData[rootInstance] = { MeshId = { instance = v.editable, created = false } }
		end
	end
	return editableMeshesFromSharedData
end

function BoundingBoxAccurate.run(call, p)
	local assetType = getAssetTypeFromUploadEnum(p) -- inferred equivalent call
	if not assetType then
		return
	end

	local rootInstance = p.rootInstance
	local editableMeshesFromSharedData = buildEditableMeshesFromSharedData(p)

	local isBackend = p.consumerConfig.validationEnv == ValidationEnums.ValidationEnv.Backend

	local v = {
		assetTypeEnum = assetType,
		isServer = isBackend,
		editableMeshes = editableMeshesFromSharedData,
		shouldYield = false,
	}

	local boundsViews = AccurateBoundingBoxRasterUtil.getBoundsViewsForAssetType(assetType)
	local success, reasons = bodyAssetMasksRenderer.new(rootInstance, boundsViews, v)
	if not success then
		if reasons then
			for _, reason in reasons do
				call:fail(ErrorSourceStrings.Keys.BoundingBox_ValidationFailed, { reason = reason })
			end
		end
		return
	end

	local success2, reasons2 = AccurateBoundingBoxRasterUtil.validate(rootInstance, reasons, v)

	if not success2 and reasons2 then
		for _, reason in reasons2 do
			call:fail(ErrorSourceStrings.Keys.BoundingBox_ValidationFailed, { reason = reason })
		end
	end
end

return BoundingBoxAccurate