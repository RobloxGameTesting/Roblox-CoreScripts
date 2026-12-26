local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local CurveAnimationHierarchyUtils = require(Package.util.CurveAnimationHierarchyUtils)

local CurveAnimJointsManipulated = {}

CurveAnimJointsManipulated.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimJointsManipulated.requiredData = { ValidationEnums.SharedDataMember.curveAnimations }
CurveAnimJointsManipulated.expectedFailures = {}
CurveAnimJointsManipulated.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

function CurveAnimJointsManipulated.run(call, p)
	for _, curveAnimation in p.curveAnimations do
		local bodyPartFolderRoot = CurveAnimationHierarchyUtils.getBodyPartFolderRoot(curveAnimation)
		if not bodyPartFolderRoot then
			call:fail(ErrorSourceStrings.Keys.CurveAnim_NoJointManipulation)
			return
		end

		local descendants = bodyPartFolderRoot:GetDescendants()
		table.insert(descendants, bodyPartFolderRoot)
		local found = false
		for _, folder in descendants do
			if folder:IsA("Folder") and CurveAnimationHierarchyUtils.getBodyPartToParentMap()[folder.Name] then
				local position = folder:FindFirstChild("Position")
				local rotation = folder:FindFirstChild("Rotation")
				if position and position:IsA("Vector3Curve") and rotation and rotation:IsA("EulerRotationCurve") then
					found = true
					break
				end
			end
		end

		if not found then
			call:fail(ErrorSourceStrings.Keys.CurveAnim_NoJointManipulation)
			return
		end
	end
end

return CurveAnimJointsManipulated