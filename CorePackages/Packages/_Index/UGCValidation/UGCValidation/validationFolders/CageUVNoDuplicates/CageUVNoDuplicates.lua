local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local WrapTargetCageUVReferenceValues = require(Package.WrapTargetCageUVReferenceValues)

local getFIntUGCValidateCageDuplicateUVThreshold = require(Package.flags.getFIntUGCValidateCageDuplicateUVThreshold)

local CageUVNoDuplicates = {}

CageUVNoDuplicates.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
}

CageUVNoDuplicates.requiredData = {
	ValidationEnums.SharedDataMember.innerCagesData,
	ValidationEnums.SharedDataMember.outerCagesData,
}

CageUVNoDuplicates.conditionalData = {}

CageUVNoDuplicates.expectedFailures = {}

function CageUVNoDuplicates.run(call, p)
	local list = {}
	for _, wrapTargetCageUVReferenceValue in pairs(WrapTargetCageUVReferenceValues) do
		for _, v in pairs(wrapTargetCageUVReferenceValue) do
			table.insert(list, v)
		end
	end

	local function checkCage(cagesData, flag: boolean)
		for partName, item in cagesData do
			local count = UGCValidationService:ValidateEditableMeshUVDuplicates(list, item.editable)

			if getFIntUGCValidateCageDuplicateUVThreshold() < count then
				call:fail(ErrorSourceStrings.Keys.CageUV_ExtraDuplicateUVs, {
					count = tostring(count),
					cageType = flag and "inner" or "outer",
					partName = partName,
				})
			end
		end
	end

	checkCage(p.innerCagesData, true)
	checkCage(p.outerCagesData, false)
end

return CageUVNoDuplicates