local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFIntMaxTotalSurfaceArea = require(Package.flags.getFIntMaxTotalSurfaceArea)
local SurfaceAreaBounded = {}
SurfaceAreaBounded.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
SurfaceAreaBounded.requiredData = { ValidationEnums.SharedDataMember.renderMeshesData }
SurfaceAreaBounded.expectedFailures = {}

function SurfaceAreaBounded.run(call, p)
	for meshName, v in p.renderMeshesData do
		local editableMeshTotalSurfaceArea = UGCValidationService:CalculateEditableMeshTotalSurfaceArea(
			v.editable,
			v.scale
		)

		if getFIntMaxTotalSurfaceArea() < editableMeshTotalSurfaceArea then
			call:fail(ErrorSourceStrings.Keys.MeshGeometry_SurfaceAreaExceeded, {
				meshName = meshName,
				surfaceArea = string.format("%.2f", editableMeshTotalSurfaceArea),
				maxSurfaceArea = tostring(getFIntMaxTotalSurfaceArea()),
			})
		end
	end
end

return SurfaceAreaBounded