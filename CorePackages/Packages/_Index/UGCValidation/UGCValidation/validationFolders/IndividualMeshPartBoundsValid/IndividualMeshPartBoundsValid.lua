local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local ValidationRulesUtil = require(Package.util.ValidationRulesUtil)

local getFFlagUGCValidateIndividualMeshPartBounds = require(Package.flags.getFFlagUGCValidateIndividualMeshPartBounds)

local getEngineFeatureEngineUGCValidateMeshPartBoundsFromRules = require(Package.flags.getEngineFeatureEngineUGCValidateMeshPartBoundsFromRules)

local IndividualMeshPartBoundsValid = {}

IndividualMeshPartBoundsValid.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
IndividualMeshPartBoundsValid.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.uploadEnum,
	ValidationEnums.SharedDataMember.renderMeshesData,
}
IndividualMeshPartBoundsValid.conditionalData = {}
IndividualMeshPartBoundsValid.fflag = getFFlagUGCValidateIndividualMeshPartBounds
IndividualMeshPartBoundsValid.expectedFailures = {}
IndividualMeshPartBoundsValid.prereqTests = {}

function IndividualMeshPartBoundsValid.run(call, p)
	local rootInstance = p.rootInstance
	local renderMeshesData = p.renderMeshesData
	local meshPartBoundsMin, meshPartBoundsMax

	if getEngineFeatureEngineUGCValidateMeshPartBoundsFromRules() then
		local meshRules = ValidationRulesUtil:getRules().MeshRules
		meshPartBoundsMin = meshRules.MeshPartBoundsMin
		meshPartBoundsMax = meshRules.MeshPartBoundsMax
	else
		meshPartBoundsMin = 0.05
		meshPartBoundsMax = 4
	end

	for partName, v in renderMeshesData do
		local vector = v.originalSize * v.scale

		local function checkAxis(axis: string, p: number)
			if meshPartBoundsMin > p then
				call:fail(ErrorSourceStrings.Keys.MeshPartBounds_TooSmall, {
					partName = partName,
					axis = axis,
					currentSize = string.format("%.2f", p),
					minSize = string.format("%.2f", meshPartBoundsMin),
				}, rootInstance)
			elseif meshPartBoundsMax < p then
				call:fail(ErrorSourceStrings.Keys.MeshPartBounds_TooLarge, {
					partName = partName,
					axis = axis,
					currentSize = string.format("%.2f", p),
					maxSize = string.format("%.2f", meshPartBoundsMax),
				}, rootInstance)
			end
		end

		checkAxis("X", vector.X)
		checkAxis("Y", vector.Y)
		checkAxis("Z", vector.Z)
	end
end

return IndividualMeshPartBoundsValid