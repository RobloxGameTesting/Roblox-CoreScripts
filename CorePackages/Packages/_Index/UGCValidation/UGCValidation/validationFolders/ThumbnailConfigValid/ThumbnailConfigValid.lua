local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local defineFastFlag = game:DefineFastFlag("UGCValidationAddThumbnailFrustumCheckingv2", false)

local ThumbnailConfigValid = {}

ThumbnailConfigValid.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
}
ThumbnailConfigValid.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.renderMeshesData,
	ValidationEnums.SharedDataMember.uploadEnum,
}
ThumbnailConfigValid.expectedFailures = {}

function ThumbnailConfigValid.run(call, data)
	local rootInstance = data.rootInstance

	local assetType = data.uploadEnum and data.uploadEnum.assetType
	if assetType == Enum.AssetType.EyebrowAccessory or assetType == Enum.AssetType.EyelashAccessory then
		return
	end

	local thumbnailConfiguration = rootInstance:FindFirstChild("ThumbnailConfiguration")
	if not thumbnailConfiguration then
		return
	end

	local handle = rootInstance:FindFirstChild("Handle")
	if not handle or not handle:IsA("BasePart") then
		return
	end

	local thumbnailCameraTarget = thumbnailConfiguration:FindFirstChild("ThumbnailCameraTarget")
	if not thumbnailCameraTarget then
		return
	end

	if thumbnailCameraTarget.Value ~= handle then
		call:fail(ErrorSourceStrings.Keys.ThumbnailInvalidTarget, {
			ExpectedTarget = handle:GetFullName(),
		})

		return
	end

	if game:GetEngineFeature("EngineUGCValidateThumbnailerMeshInFrustum") and defineFastFlag then
		local renderMeshesData = data.renderMeshesData
		if not renderMeshesData then
			return
		end

		local entry = renderMeshesData[handle.Name]
		if not entry then
			return
		end

		local value = thumbnailCameraTarget.Value
		local cframe = value.CFrame
		local thumbnailCameraValue = thumbnailConfiguration:FindFirstChild("ThumbnailCameraValue")
		if not thumbnailCameraValue then
			return
		end

		local product = cframe * thumbnailCameraValue.Value
		local scale = entry.scale

		if UGCValidationService:CheckEditableMeshInCameraFrustum(
			entry.editable,
			scale,
			cframe,
			product
		) == false then
			call:fail(ErrorSourceStrings.Keys.ThumbnailOutsideView, {
				InstancePath = handle:GetFullName(),
			})
		end
	end
end

return ThumbnailConfigValid