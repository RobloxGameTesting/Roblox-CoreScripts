local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local CurveAnimationHierarchyUtils = require(Package.util.CurveAnimationHierarchyUtils)
local CurveAnimBoneHierarchyUtils = require(Package.util.CurveAnimBoneHierarchyUtils)

local CurveAnimBonesHaveValidNames = {}

CurveAnimBonesHaveValidNames.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimBonesHaveValidNames.requiredData = { ValidationEnums.SharedDataMember.curveAnimations }
CurveAnimBonesHaveValidNames.conditionalData = { ValidationEnums.SharedDataMember.curveAnimBoneData }
CurveAnimBonesHaveValidNames.expectedFailures = {}
CurveAnimBonesHaveValidNames.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

function CurveAnimBonesHaveValidNames.run(call, p)
	for _, curveAnimation in p.curveAnimations do
		for _, folder in curveAnimation:GetDescendants() do
			if not folder:IsA("Folder") then
				continue
			end

			local folderHasAnimationTracks = CurveAnimationHierarchyUtils.folderHasAnimationTracks(folder)
			local bodyPartFolderNameValid = CurveAnimationHierarchyUtils.isBodyPartFolderNameValid(folder.Name)
			local boneFolderName = CurveAnimBoneHierarchyUtils.isBoneFolderName(folder.Name)

			if folderHasAnimationTracks and not bodyPartFolderNameValid and not boneFolderName then
				call:fail(ErrorSourceStrings.Keys.CurveAnim_InvalidBoneName, {
					boneName = folder.Name,
				})
			end
		end
	end
end

return CurveAnimBonesHaveValidNames