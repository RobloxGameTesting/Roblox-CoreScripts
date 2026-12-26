local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local CageUVAreaValid = {}

CageUVAreaValid.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}

CageUVAreaValid.requiredData = { ValidationEnums.SharedDataMember.outerCagesData }

CageUVAreaValid.conditionalData = {}

CageUVAreaValid.expectedFailures = {}

function CageUVAreaValid.run(call, p)
	for partName, v in p.outerCagesData do
		local result = UGCValidationService:ValidateEditableMeshCageUVTriangleArea(v.editable)
		if not result then
			call:fail(ErrorSourceStrings.Keys.CageUV_ZeroAreaTriangle, { partName = partName })
		end
	end
end

return CageUVAreaValid