local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local WrapTargetCageUVReferenceValues = require(Package.WrapTargetCageUVReferenceValues)

local CageUVValuesCorrect = {}

CageUVValuesCorrect.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}

CageUVValuesCorrect.requiredData = { ValidationEnums.SharedDataMember.outerCagesData }

CageUVValuesCorrect.conditionalData = {}

CageUVValuesCorrect.expectedFailures = {}

function CageUVValuesCorrect.run(call, p)
	for partName, v in p.outerCagesData do
		local wrapTargetCageUVReferenceValue = WrapTargetCageUVReferenceValues[partName]
		if
			wrapTargetCageUVReferenceValue
			and not UGCValidationService:ValidateEditableMeshUVValuesInReference(
				wrapTargetCageUVReferenceValue,
				v.editable
			)
		then
			call:fail(ErrorSourceStrings.Keys.CageUV_InvalidUVValue, { partName = partName })
		end
	end
end

return CageUVValuesCorrect