local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local CurveAnimLoopingRequired = {}

CurveAnimLoopingRequired.categories = { ValidationEnums.UploadCategory.ANIMATION }
CurveAnimLoopingRequired.requiredData = {
	ValidationEnums.SharedDataMember.curveAnimations,
	ValidationEnums.SharedDataMember.uploadEnum,
}
CurveAnimLoopingRequired.expectedFailures = {}
CurveAnimLoopingRequired.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

function CurveAnimLoopingRequired.run(call, p)
	if p.uploadEnum.assetType == Enum.AssetType.JumpAnimation then
		return
	end

	for _, curveAnimation in p.curveAnimations do
		if not curveAnimation.Loop then
			call:fail(ErrorSourceStrings.Keys.CurveAnim_LoopingNotEnabled, {
				animationName = curveAnimation:GetFullName(),
			})
		end
	end
end

return CurveAnimLoopingRequired