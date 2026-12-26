local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getAllInstancesIsA = require(Package.util.getAllInstancesIsA)
local R15plusUtils = require(Package.util.R15plusUtils)
local Vector3Utils = require(Package.util.Vector3Utils)
local CFrameUtils = require(Package.util.CFrameUtils)
local BoneCFramesInBounds = {}

local defineFastInt = game:DefineFastInt("UGCValidationBoneCFrameBoundsMultiplierHundredths", 110)

BoneCFramesInBounds.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
BoneCFramesInBounds.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.renderMeshesData,
}
BoneCFramesInBounds.fflag = R15plusUtils.checkFlagEnabledForAllowHrd
local maxDistance = game:DefineFastInt("UGCValidationMinimumJointDistanceHundredths", 5) / 100

function BoneCFramesInBounds.run(call, p)
	local rootInstance = p.rootInstance
	local v = defineFastInt / 100

	for _, part in (getAllInstancesIsA(rootInstance, "MeshPart")) do
		local entry = p.renderMeshesData[part.Name]
		if not entry then
			continue
		end

		local v2 = entry.originalSize * entry.scale * v / 2
		local inverse = part.CFrame:Inverse()

		for _, reportingInstance in (getAllInstancesIsA(part, "Bone")) do
			call:setReportingInstance(reportingInstance)
			local position = (inverse * reportingInstance.WorldCFrame).Position

			if not Vector3Utils.isInRange(position, -v2, v2) then
				call:fail(ErrorSourceStrings.Keys.HrdBone_OutOfBounds, {
					bonePath = reportingInstance:GetFullName(),
					partName = part.Name,
				})
			end

			if not CFrameUtils.fuzzyEq(reportingInstance.Transform, CFrame.identity) then
				call:fail(ErrorSourceStrings.Keys.HrdBone_TransformNotIdentity, {
					bonePath = reportingInstance:GetFullName(),
				})
			end

			if reportingInstance.Parent:IsA("Bone") and reportingInstance.Position.Magnitude < maxDistance then
				call:fail(ErrorSourceStrings.Keys.HrdBone_TooCloseToParent, {
					bonePath = reportingInstance:GetFullName(),
				})
			end
		end
	end
end

return BoneCFramesInBounds