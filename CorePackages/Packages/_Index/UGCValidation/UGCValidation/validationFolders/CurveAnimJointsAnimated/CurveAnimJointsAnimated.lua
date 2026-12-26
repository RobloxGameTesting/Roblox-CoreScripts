local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local CurveAnimJointsAnimated = {}

CurveAnimJointsAnimated.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimJointsAnimated.requiredData = {
	ValidationEnums.SharedDataMember.curveAnimations,
	ValidationEnums.SharedDataMember.curveAnimComputedFrames,
}
CurveAnimJointsAnimated.expectedFailures = {}
CurveAnimJointsAnimated.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

local function validateCurveAnimClip(call, curveAnimComputedFrame)
	local fullName = curveAnimComputedFrame.animation and curveAnimComputedFrame.animation:GetFullName()
	for _, track in curveAnimComputedFrame.tracks do
		if track.pos or track.rot then
			return
		end
	end
	call:fail(
		ErrorSourceStrings.Keys.CurveAnim_NoJointManipulation,
		{ animationName = fullName },
		curveAnimComputedFrame.animation
	)
end

function CurveAnimJointsAnimated.run(object, p)
	for _, curveAnimComputedFrame in p.curveAnimComputedFrames do
		validateCurveAnimClip(object, curveAnimComputedFrame)
	end
end

return CurveAnimJointsAnimated