local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local floatEquals = require(Package.util.floatEquals)

local getFIntMaxCoplanarIntersectionsPercentage = require(Package.flags.getFIntMaxCoplanarIntersectionsPercentage)
local getFFlagUGCValidateCoplanarTriTestBody = require(Package.flags.getFFlagUGCValidateCoplanarTriTestBody)

local NoCoplanarTriangles = {}

NoCoplanarTriangles.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
}

NoCoplanarTriangles.requiredData = { ValidationEnums.SharedDataMember.renderMeshesData }

NoCoplanarTriangles.expectedFailures = {}

function NoCoplanarTriangles.run(call, p)
	local uploadCategory = p.uploadCategory

	local flag = uploadCategory == ValidationEnums.UploadCategory.TORSO_AND_LIMBS
		or uploadCategory == ValidationEnums.UploadCategory.DYNAMIC_HEAD
	if flag and not getFFlagUGCValidateCoplanarTriTestBody() then
		return
	end

	for meshName, v in p.renderMeshesData do
		local editable = v.editable
		local scale = v.scale

		local originalSize = v.originalSize
		if floatEquals(originalSize.X, 0) or floatEquals(originalSize.Y, 0) or floatEquals(originalSize.Z, 0) then
			continue
		end

		local editableMeshTriCount = UGCValidationService:GetEditableMeshTriCount(editable)
		local maxIntersections = math.floor(getFIntMaxCoplanarIntersectionsPercentage() / 100 * editableMeshTriCount)

		local isEditableMeshNumCoplanarIntersectionsOverLimit = UGCValidationService:IsEditableMeshNumCoplanarIntersectionsOverLimit(
			editable,
			maxIntersections,
			scale,
			true
		)

		if isEditableMeshNumCoplanarIntersectionsOverLimit then
			call:fail(ErrorSourceStrings.Keys.CoplanarTri_TooMany, {
				MeshName = meshName,
				MaxIntersections = tostring(maxIntersections),
				TriangleCount = tostring(editableMeshTriCount),
			})
		end
	end
end

return NoCoplanarTriangles