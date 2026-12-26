local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local TriangleAreaValid = {}
TriangleAreaValid.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
TriangleAreaValid.requiredData = { ValidationEnums.SharedDataMember.renderMeshesData }
TriangleAreaValid.conditionalData = { ValidationEnums.SharedDataMember.outerCagesData }
TriangleAreaValid.expectedFailures = {}

local function checkTriangleArea(call, editable, meshName: string) -- 2 equivalent calls inferred from this helper
	local result = UGCValidationService:ValidateEditableMeshTriangleArea(editable)

	if not result then
		call:fail(ErrorSourceStrings.Keys.MeshGeometry_ZeroAreaTriangle, { meshName = meshName })
	end
end

function TriangleAreaValid.run(object, p)
	for k, v in p.renderMeshesData do
		checkTriangleArea(object, v.editable, k) -- inferred equivalent call
	end

	if p.outerCagesData then
		for k, v in p.outerCagesData do
			checkTriangleArea(object, v.editable, k .. "OuterCage") -- inferred equivalent call
		end
	end
end

return TriangleAreaValid