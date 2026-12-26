local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFIntUGCLCCageVerticesSimilarityMaximum = require(Package.flags.getFIntUGCLCCageVerticesSimilarityMaximum)

local VerticesNotCoincident = {}

VerticesNotCoincident.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
}
VerticesNotCoincident.requiredData = {
	ValidationEnums.SharedDataMember.innerCagesData,
	ValidationEnums.SharedDataMember.outerCagesData,
}
VerticesNotCoincident.expectedFailures = {}

function VerticesNotCoincident.run(call, p)
	local fIntUGCLCCageVerticesSimilarityMaximum = getFIntUGCLCCageVerticesSimilarityMaximum()

	local list = {}
	for k, data in p.innerCagesData do
		table.insert(list, { name = k .. " (inner cage)", data = data })
	end
	for k, data in p.outerCagesData do
		table.insert(list, { name = k .. " (outer cage)", data = data })
	end

	for _, item in list do
		local editableMeshVerticesSimilarityRate = UGCValidationService:GetEditableMeshVerticesSimilarityRate(
			item.data.editable,
			Vector3.one
		)

		local percentage = math.floor(editableMeshVerticesSimilarityRate * 100)
		if percentage > fIntUGCLCCageVerticesSimilarityMaximum then
			call:fail(ErrorSourceStrings.Keys.VerticesNotCoincident_TooManySimilar, {
				cageName = item.name,
				percentage = tostring(percentage),
				threshold = tostring(fIntUGCLCCageVerticesSimilarityMaximum),
			})
		end
	end
end

return VerticesNotCoincident