local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFIntUniqueUVTolerance = require(Package.flags.getFIntUniqueUVTolerance)

local CageUVCountValid = {}

CageUVCountValid.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}

CageUVCountValid.requiredData = { ValidationEnums.SharedDataMember.outerCagesData }

CageUVCountValid.conditionalData = {}

CageUVCountValid.expectedFailures = {}

function CageUVCountValid.run(call, p)
	for partName, v in p.outerCagesData do
		local requiredUVCount = Constants.WRAP_TARGET_CAGE_MESH_UV_COUNTS[partName]
		if not requiredUVCount then
			continue
		end

		local actualUVCount = UGCValidationService:CalculateEditableMeshUniqueUVCount(v.editable)

		if math.abs(actualUVCount - requiredUVCount) > getFIntUniqueUVTolerance() then
			call:fail(ErrorSourceStrings.Keys.CageUV_IncorrectUVCount, {
				partName = partName,
				requiredUVCount = tostring(requiredUVCount),
				actualUVCount = tostring(actualUVCount),
			})
		end
	end
end

return CageUVCountValid