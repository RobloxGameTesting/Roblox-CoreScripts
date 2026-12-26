local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFIntUGCValidateCageMeshDistanceThreshold = require(Package.flags.getFIntUGCValidateCageMeshDistanceThreshold)
local getFFlagUGCValidationEyebrowEyelashSupport = require(Package.flags.getFFlagUGCValidationEyebrowEyelashSupport)

local CageMeshDistanceBounded = {}

CageMeshDistanceBounded.categories = { ValidationEnums.UploadCategory.LAYERED_CLOTHING }
CageMeshDistanceBounded.requiredData = {
	ValidationEnums.SharedDataMember.renderMeshesData,
	ValidationEnums.SharedDataMember.innerCagesData,
	ValidationEnums.SharedDataMember.outerCagesData,
}
CageMeshDistanceBounded.expectedFailures = {}

function CageMeshDistanceBounded.run(call, data)
	if getFFlagUGCValidationEyebrowEyelashSupport() then
		local assetType = data.uploadEnum.assetType
		if assetType == Enum.AssetType.EyebrowAccessory or assetType == Enum.AssetType.EyelashAccessory then
			return
		end
	end

	local handle = data.renderMeshesData.Handle
	if handle == nil then
		return
	end

	local innerCagesDataHandle = data.innerCagesData.Handle
	local outerCagesDataHandle = data.outerCagesData.Handle
	if innerCagesDataHandle == nil or outerCagesDataHandle == nil then
		return
	end

	local averageEditableCageMeshDistance = UGCValidationService:CalculateAverageEditableCageMeshDistance(
		innerCagesDataHandle.editable,
		outerCagesDataHandle.editable,
		handle.editable,
		innerCagesDataHandle.origin,
		outerCagesDataHandle.origin
	)

	local fIntUGCValidateCageMeshDistanceThreshold = getFIntUGCValidateCageMeshDistanceThreshold()
	if
		fIntUGCValidateCageMeshDistanceThreshold < averageEditableCageMeshDistance * 100
		or averageEditableCageMeshDistance < 0
	then
		if averageEditableCageMeshDistance < 0 then
			call:fail(ErrorSourceStrings.Keys.CageMeshDistanceBounded_MeshOutsideCage, {})
		else
			call:fail(ErrorSourceStrings.Keys.CageMeshDistanceBounded_DistanceTooHigh, {
				distance = string.format("%.2f", averageEditableCageMeshDistance),
			})
		end
	end
end

return CageMeshDistanceBounded