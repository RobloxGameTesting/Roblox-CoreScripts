local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local AssetCalculator = require(Package.util.AssetCalculator)

local GetFStringUGCValidationMaxCageDistance = require(Package.flags.GetFStringUGCValidationMaxCageDistance)

local BodyPartCageDistanceValid = {}

BodyPartCageDistanceValid.categories = { ValidationEnums.UploadCategory.FULL_BODY }
BodyPartCageDistanceValid.requiredData = {
	ValidationEnums.SharedDataMember.renderMeshesData,
	ValidationEnums.SharedDataMember.outerCagesData,
}
BodyPartCageDistanceValid.expectedFailures = {}

function BodyPartCageDistanceValid.run(call, data)
	local childrenByName = {}
	for _, child in data.rootInstance:GetChildren() do
		childrenByName[child.Name] = child
	end

	if next(childrenByName) == nil then
		return
	end

	local allTransformsForFullBody = AssetCalculator.calculateAllTransformsForFullBody(childrenByName)

	local list = {}
	for name, child in childrenByName do
		local entry = data.renderMeshesData[name]
		local entry2 = data.outerCagesData[name]

		if entry == nil or entry2 == nil then
			continue
		end

		local scale = child.Size / entry.originalSize

		table.insert(list, {
			renderMesh = entry.editable,
			outerCage = entry2.editable,
			renderMeshTransform = allTransformsForFullBody[name],
			outerCageLocalTransform = entry2.origin,
			scale = scale,
			name = name,
		})
	end

	if #list == 0 then
		return
	end

	local bodyMaxCageDistance, partName = UGCValidationService:CalculateBodyMaxCageDistance(list)

	local number = GetFStringUGCValidationMaxCageDistance.asNumber()
	if bodyMaxCageDistance > number then
		call:fail(ErrorSourceStrings.Keys.BodyPartCageDistanceValid_TooFar, {
			partName = partName,
			distance = string.format("%.2f", bodyMaxCageDistance),
			maxDistance = GetFStringUGCValidationMaxCageDistance.asString(),
		})
	end
end

return BodyPartCageDistanceValid