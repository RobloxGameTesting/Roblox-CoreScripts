local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local GetFStringUGCValidateAnimationHeightTol = require(Package.flags.GetFStringUGCValidateAnimationHeightTol)
local GetFStringUGCValidationMaxAnimationBounds = require(Package.flags.GetFStringUGCValidationMaxAnimationBounds)
local getFIntUGCValidateMaxAnimationFPS = require(Package.flags.getFIntUGCValidateMaxAnimationFPS)
local CurveAnimBoundsValid = {}

CurveAnimBoundsValid.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimBoundsValid.requiredData = {
	ValidationEnums.SharedDataMember.curveAnimations,
	ValidationEnums.SharedDataMember.curveAnimComputedFrames,
}
CurveAnimBoundsValid.expectedFailures = {}
CurveAnimBoundsValid.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

local function validateCurveAnimClip(call, curveAnimComputedFrame)
	local fullName = curveAnimComputedFrame.animation and curveAnimComputedFrame.animation:GetFullName()
	local animFrames = curveAnimComputedFrame.animFrames
	local animLength = curveAnimComputedFrame.animLength
	local interval = 1 / getFIntUGCValidateMaxAnimationFPS()

	local number = GetFStringUGCValidateAnimationHeightTol.asNumber()
	local number2 = GetFStringUGCValidationMaxAnimationBounds.asNumber()

	for i, animFrame in animFrames do
		for bodyPart, v in animFrame do
			if number > v.Position.Y then
				local state = {
					time = string.format("%.2f", math.min(animLength, (i - 1) * interval)),
					bodyPart = bodyPart,
					height = string.format("%.2f", v.Position.Y),
					minHeight = GetFStringUGCValidateAnimationHeightTol.asString(),
				}
				if fullName then
					state.animationName = fullName
				end
				call:fail(ErrorSourceStrings.Keys.CurveAnim_PartTooLow, state, curveAnimComputedFrame.animation)
				return
			end
			if v.Position.Magnitude > number2 then
				local state = {
					time = string.format("%.2f", math.min(animLength, (i - 1) * interval)),
					bodyPart = bodyPart,
					distance = string.format("%.2f", v.Position.Magnitude),
					maxDistance = GetFStringUGCValidationMaxAnimationBounds.asString(),
				}
				if fullName then
					state.animationName = fullName
				end
				call:fail(ErrorSourceStrings.Keys.CurveAnim_PartTooFar, state, curveAnimComputedFrame.animation)
				return
			end
		end
	end
end

function CurveAnimBoundsValid.run(object, p)
	for _, curveAnimComputedFrame in p.curveAnimComputedFrames do
		validateCurveAnimClip(object, curveAnimComputedFrame)
	end
end

return CurveAnimBoundsValid