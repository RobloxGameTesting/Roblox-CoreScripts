local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local CurveAnimationHierarchyUtils = require(Package.util.CurveAnimationHierarchyUtils)

local getFFlagUGCValidateMaxTotalInstances = require(Package.flags.getFFlagUGCValidateMaxTotalInstances)

local CurveAnimHierarchyCorrect = {}

CurveAnimHierarchyCorrect.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimHierarchyCorrect.requiredData = { ValidationEnums.SharedDataMember.curveAnimations }
CurveAnimHierarchyCorrect.expectedFailures = {}
CurveAnimHierarchyCorrect.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

function CurveAnimHierarchyCorrect.run(call, p)
	for _, curveAnimation in p.curveAnimations do
		local count = #curveAnimation:GetDescendants()
		if getFFlagUGCValidateMaxTotalInstances() < count then
			call:fail(ErrorSourceStrings.Keys.CurveAnim_TooManyDescendants, {
				count = tostring(count),
				maxAllowed = tostring(getFFlagUGCValidateMaxTotalInstances()),
			})
			return
		end

		local count2 = 0
		for _, folder in curveAnimation:GetChildren() do
			if folder:IsA("Folder") and CurveAnimationHierarchyUtils.isBodyPartFolderNameValid(folder.Name) then
				count2 += 1
				if count2 > 1 then
					call:fail(ErrorSourceStrings.Keys.CurveAnim_MultipleBodyRoots)
					return
				end
			end
		end

		if count2 == 0 then
			call:fail(ErrorSourceStrings.Keys.CurveAnim_NoBodyRoot)
			return
		end

		for _, child in curveAnimation:GetChildren() do
			if child:IsA("MarkerCurve") or child:IsA("AnimationRigData") then
				if #child:GetChildren() > 0 then
					call:fail(ErrorSourceStrings.Keys.CurveAnim_ChildrenOnMarkerOrRig)
					return
				end
			elseif not child:IsA("Folder") then
				call:fail(ErrorSourceStrings.Keys.CurveAnim_UnexpectedChild, {
					childName = child.Name,
				})
				return
			end
		end
	end
end

return CurveAnimHierarchyCorrect