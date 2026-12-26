local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFIntUGCValidateTriangleLimitTolerance = require(Package.flags.getFIntUGCValidateTriangleLimitTolerance)
local TriangleCountBounded = {
	categories = {
		ValidationEnums.UploadCategory.LAYERED_CLOTHING,
		ValidationEnums.UploadCategory.EYEBROW_EYELASH,
		ValidationEnums.UploadCategory.RIGID_ACCESSORY,
		ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
		ValidationEnums.UploadCategory.DYNAMIC_HEAD,
	},
	requiredData = { ValidationEnums.SharedDataMember.renderMeshesData },
	expectedFailures = {},
}
local function runAccessoryCheck(call, p)
	local MAX_HAT_TRIANGLES = Constants.MAX_HAT_TRIANGLES

	for meshName, v in p.renderMeshesData do
		local editableMeshTriCount = UGCValidationService:GetEditableMeshTriCount(v.editable)

		if editableMeshTriCount > MAX_HAT_TRIANGLES then
			call:fail(ErrorSourceStrings.Keys.MeshGeometry_TriangleCountExceeded, {
				meshName = meshName,
				triangleCount = tostring(editableMeshTriCount),
				maxTriangles = tostring(MAX_HAT_TRIANGLES),
			})
		end
	end
end

local function runBodyPartCheck(call, p)
	local name = p.uploadEnum.assetType.Name
	local maxTriangles = Constants.ASSET_RENDER_MESH_MAX_TRIANGLES[name]

	if not maxTriangles then
		return
	end

	local triangleCount = 0
	for _, v in p.renderMeshesData do
		local editableMeshTriCount = UGCValidationService:GetEditableMeshTriCount(v.editable)
		triangleCount += editableMeshTriCount
	end

	local v = getFIntUGCValidateTriangleLimitTolerance() / 100
	local sum = maxTriangles + maxTriangles * v

	if triangleCount > sum then
		call:fail(ErrorSourceStrings.Keys.MeshGeometry_TotalTriangleCountExceeded, {
			triangleCount = tostring(triangleCount),
			assetTypeName = name,
			maxTriangles = tostring(maxTriangles),
		})
	end
end

function TriangleCountBounded.run(object, p)
	if
		p.uploadCategory == ValidationEnums.UploadCategory.TORSO_AND_LIMBS
		or p.uploadCategory == ValidationEnums.UploadCategory.DYNAMIC_HEAD
	then
		runBodyPartCheck(object, p)
	else
		runAccessoryCheck(object, p)
	end
end

return TriangleCountBounded