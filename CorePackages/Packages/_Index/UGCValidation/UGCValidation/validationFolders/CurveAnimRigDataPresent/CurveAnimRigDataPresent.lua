local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local CurveAnimBoneHierarchyUtils = require(Package.util.CurveAnimBoneHierarchyUtils)

local getEngineFeatureIsValidR15Plus = require(Package.flags.getEngineFeatureIsValidR15Plus)

local CurveAnimRigDataPresent = {}

CurveAnimRigDataPresent.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimRigDataPresent.requiredData = { ValidationEnums.SharedDataMember.curveAnimations }
CurveAnimRigDataPresent.expectedFailures = {}
CurveAnimRigDataPresent.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

function CurveAnimRigDataPresent.run(call, p)
	for _, curveAnimation in p.curveAnimations do
		local count = 0
		for _, animationRigData in curveAnimation:GetChildren() do
			if animationRigData:IsA("AnimationRigData") then
				count += 1
				if count > 1 then
					call:fail(ErrorSourceStrings.Keys.CurveAnim_MultipleRigData)
					return
				end
			end
		end

		if count == 0 then
			call:fail(ErrorSourceStrings.Keys.CurveAnim_NoRigData)
			return
		end

		if CurveAnimBoneHierarchyUtils.hasBoneFolders(curveAnimation) then
			if getEngineFeatureIsValidR15Plus() then
				for _, animationRigData in curveAnimation:GetChildren() do
					if animationRigData:IsA("AnimationRigData") and not animationRigData:IsValidR15Plus() then
						call:fail(ErrorSourceStrings.Keys.CurveAnim_InvalidRigDataR15Plus)
						return
					end
				end
			end
		else
			for _, animationRigData in curveAnimation:GetChildren() do
				if animationRigData:IsA("AnimationRigData") and not animationRigData:IsValidR15() then
					call:fail(ErrorSourceStrings.Keys.CurveAnim_InvalidRigData)
					return
				end
			end
		end
	end
end

return CurveAnimRigDataPresent