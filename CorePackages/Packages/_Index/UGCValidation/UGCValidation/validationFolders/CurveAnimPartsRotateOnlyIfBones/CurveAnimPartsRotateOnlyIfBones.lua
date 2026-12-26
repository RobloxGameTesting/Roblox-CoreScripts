local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local CurveAnimationHierarchyUtils = require(Package.util.CurveAnimationHierarchyUtils)
local CurveAnimBoneHierarchyUtils = require(Package.util.CurveAnimBoneHierarchyUtils)
local CurveAnimTranslationUtils = require(Package.util.CurveAnimTranslationUtils)

local defineFastInt = game:DefineFastInt("UGCValidateBodyPartTranslationMaxDistanceHundredths", 100)

local defineFastInt2 = game:DefineFastInt("UGCValidateLowerTorsoTranslationMaxDistanceHundredths", 200)

local CurveAnimPartsRotateOnlyIfBones = {}

CurveAnimPartsRotateOnlyIfBones.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimPartsRotateOnlyIfBones.requiredData = { ValidationEnums.SharedDataMember.curveAnimations }
CurveAnimPartsRotateOnlyIfBones.conditionalData = {}
CurveAnimPartsRotateOnlyIfBones.expectedFailures = {}
CurveAnimPartsRotateOnlyIfBones.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

function CurveAnimPartsRotateOnlyIfBones.run(call, p)
	local flag = p.uploadCategory == ValidationEnums.UploadCategory.ANIMATION

	local v = defineFastInt / 100
	local v2 = defineFastInt2 / 100

	for _, curveAnimation in p.curveAnimations do
		if not flag then
			local found = false
			for _, folder in curveAnimation:GetDescendants() do
				if folder:IsA("Folder") and CurveAnimBoneHierarchyUtils.isBoneFolderName(folder.Name) then
					found = true
					break
				end
			end
			if not found then
				continue
			end
		end

		for _, folder in curveAnimation:GetDescendants() do
			if folder:IsA("Folder") and CurveAnimationHierarchyUtils.isBodyPartFolderNameValid(folder.Name) then
				local v3 = if folder.Name == "LowerTorso" then v2 else v
				local translationExceedsThreshold, v4 = CurveAnimTranslationUtils.translationExceedsThreshold(
					folder,
					v3
				)
				if translationExceedsThreshold then
					call:fail(ErrorSourceStrings.Keys.CurveAnim_BodyPartTranslationExceedsThreshold, {
						bodyPartName = folder.Name,
						distance = string.format("%.3f", v4),
						maxDistance = string.format("%.3f", v3),
					})
				end
			end
		end
	end
end

return CurveAnimPartsRotateOnlyIfBones