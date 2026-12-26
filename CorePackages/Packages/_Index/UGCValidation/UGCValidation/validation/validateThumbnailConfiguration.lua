local UGCValidationService = game:GetService("UGCValidationService")

local defineFastFlag = game:DefineFastFlag("UGCValidationAddThumbnailFrustumCheckingv2", false)

local Package = script.Parent.Parent

local Types = require(Package.util.Types)

local Analytics = require(Package.Analytics)

local function validateThumbnailConfiguration(instance, instance2, p, vector3: Vector3, p2)
	local thumbnailConfiguration = instance:FindFirstChild("ThumbnailConfiguration")

	if thumbnailConfiguration then
		local thumbnailCameraTarget = thumbnailConfiguration:FindFirstChild("ThumbnailCameraTarget")
		if thumbnailCameraTarget.Value ~= instance2 then
			Analytics.reportFailure(
				Analytics.ErrorType.validateThumbnailConfiguration_InvalidTarget,
				nil,
				p2
			)

			return false, { string.format(
					"Invalid target asset for thumbnail generation. Expected it to be '%s'.",
					instance2:GetFullName()
				) }
		end

		if game:GetEngineFeature("EngineUGCValidateThumbnailerMeshInFrustum") and defineFastFlag then
			local value = thumbnailCameraTarget.Value
			local cframe = value.CFrame
			local thumbnailCameraValue = thumbnailConfiguration:FindFirstChild("ThumbnailCameraValue")
			local product = cframe * thumbnailCameraValue.Value

			if UGCValidationService:CheckEditableMeshInCameraFrustum(
				p.editableMesh,
				vector3,
				cframe,
				product
			) == false then
				Analytics.reportFailure(
					Analytics.ErrorType.validateThumbnailConfiguration_OutsideView,
					nil,
					p2
				)

				return false, { string.format(
						"Asset '%s' is positioned outside the thumbnail camera view. You need to reposition the asset at the center of the camera view and try again.",
						p.fullName
					) }
			end
		end
	end

	return true
end

return validateThumbnailConfiguration