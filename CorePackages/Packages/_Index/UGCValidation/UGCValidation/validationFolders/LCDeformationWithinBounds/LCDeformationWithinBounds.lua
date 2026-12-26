local UGCValidationService = game:GetService("UGCValidationService")
local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationRulesUtil = require(Package.util.ValidationRulesUtil)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local Vector3Utils = require(Package.util.Vector3Utils)
local valueToString = require(Package.util.valueToString)
local LCDeformationWithinBounds = {}

local getEngineFeatureLayeredClothingDecomposition = require(Package.flags.getEngineFeatureLayeredClothingDecomposition)

local v = game:DefineFastInt(
	"LCPostDeformSizeMultiplierEyebrowEyelashHundredths",
	100
) / 100

local byAssetType = {
	[Enum.AssetType.EyebrowAccessory] = v,
	[Enum.AssetType.EyelashAccessory] = v,
}

local v2 = game:DefineFastInt("LCPostDeformSizeMultiplierGeneralHundredths", 100) / 100

LCDeformationWithinBounds.fflag = require(Package.flags.getEngineFeatureEngineUGCValidationExactLCDeformationSize)
LCDeformationWithinBounds.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
}
LCDeformationWithinBounds.requiredData = { ValidationEnums.SharedDataMember.renderMeshesData }

function LCDeformationWithinBounds.run(call, data)
	local handle = data.rootInstance:FindFirstChild("Handle")
	local renderMeshesDataHandle = data.renderMeshesData.Handle
	local assetType = data.uploadEnum.assetType

	if handle == nil or renderMeshesDataHandle == nil then
		error("Schema should have ensured data exists for handle")
	end

	local lcSizeLimit, v = ValidationRulesUtil:getLCSizeLimit(assetType, handle)
	if not lcSizeLimit or v == nil then
		error("Could not find matching attachment on Handle for " .. assetType.Name)
	end

	local product = v * (byAssetType[assetType] or v2)

	local engineFeatureLayeredClothingDecomposition = getEngineFeatureLayeredClothingDecomposition()

	local v3
	if engineFeatureLayeredClothingDecomposition then
		v3 = UGCValidationService:GetLayeredClothingPostDeformationSizeAsync(
			data.rootInstance,
			renderMeshesDataHandle.editable,
			renderMeshesDataHandle.scale
		)
	else
		v3 = UGCValidationService:GetLayeredClothingPostDeformationSize(
			data.rootInstance,
			renderMeshesDataHandle.editable,
			renderMeshesDataHandle.scale
		)
	end

	if not Vector3Utils.isFirstLessOrEqual(v3, product) then
		call:fail(ErrorSourceStrings.Keys.LCDeformTooLarge, { maxSize = valueToString(product) }, handle)
	end
end

return LCDeformationWithinBounds