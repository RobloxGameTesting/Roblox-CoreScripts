local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local CurveAnimBoneHierarchyUtils = require(Package.util.CurveAnimBoneHierarchyUtils)
local CurveAnimTranslationUtils = require(Package.util.CurveAnimTranslationUtils)

local defineFastInt = game:DefineFastInt("UGCValidateBoneTranslationMaxDistanceHundredths", 100)

local CurveAnimBonesRotationOnly = {}

CurveAnimBonesRotationOnly.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimBonesRotationOnly.requiredData = { ValidationEnums.SharedDataMember.curveAnimations }
CurveAnimBonesRotationOnly.conditionalData = { ValidationEnums.SharedDataMember.curveAnimBoneData }
CurveAnimBonesRotationOnly.expectedFailures = {}
CurveAnimBonesRotationOnly.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

function CurveAnimBonesRotationOnly.run(call, p)
	local v = defineFastInt / 100

	for _, curveAnimation in p.curveAnimations do
		for _, folder in curveAnimation:GetDescendants() do
			if folder:IsA("Folder") and CurveAnimBoneHierarchyUtils.isBoneFolderName(folder.Name) then
				local translationExceedsThreshold, v2 = CurveAnimTranslationUtils.translationExceedsThreshold(folder, v)
				if translationExceedsThreshold then
					call:fail(ErrorSourceStrings.Keys.CurveAnim_BoneTranslationExceedsThreshold, {
						boneName = folder.Name,
						distance = string.format("%.3f", v2),
						maxDistance = string.format("%.3f", v),
					})
				end
			end
		end
	end
end

return CurveAnimBonesRotationOnly