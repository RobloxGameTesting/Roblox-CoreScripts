local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFFlagUGCValidateCurveAnimRotationSpeed = require(Package.flags.getFFlagUGCValidateCurveAnimRotationSpeed)
local getFIntUGCValidateMaxAnimationFPS = require(Package.flags.getFIntUGCValidateMaxAnimationFPS)

local getFIntUGCValidationMaxAnimationRotationSpeedPerSecond = require(Package.flags.getFIntUGCValidationMaxAnimationRotationSpeedPerSecond)
local CurveAnimRotationBounded = {}

CurveAnimRotationBounded.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimRotationBounded.requiredData = {
	ValidationEnums.SharedDataMember.curveAnimations,
	ValidationEnums.SharedDataMember.curveAnimComputedFrames,
}
CurveAnimRotationBounded.expectedFailures = {}
CurveAnimRotationBounded.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

local function validateCurveAnimClip(call, curveAnimComputedFrame)
	local fullName = curveAnimComputedFrame.animation and curveAnimComputedFrame.animation:GetFullName()
	if not getFFlagUGCValidateCurveAnimRotationSpeed() then
		return
	end

	local animFrames = curveAnimComputedFrame.animFrames
	local interval = 1 / getFIntUGCValidateMaxAnimationFPS()

	local fIntUGCValidationMaxAnimationRotationSpeedPerSecond = getFIntUGCValidationMaxAnimationRotationSpeedPerSecond()
	local ratio = fIntUGCValidationMaxAnimationRotationSpeedPerSecond / getFIntUGCValidateMaxAnimationFPS()

	local v = {}
	for i, animFrame in animFrames do
		for bodyPart, v2 in animFrame do
			local entry = v[bodyPart]
			if not entry then
				continue
			end

			local angleBetween = math.deg(math.abs(v2:AngleBetween(entry)))
			if angleBetween > ratio then
				local product = (i - 1) * interval
				local product2 = angleBetween * getFIntUGCValidateMaxAnimationFPS()

				local state = {
					time = string.format("%.2f", product),
					bodyPart = bodyPart,
					speed = string.format("%.2f", product2),
					maxSpeed = tostring(fIntUGCValidationMaxAnimationRotationSpeedPerSecond),
				}
				if fullName then
					state.animationName = fullName
				end
				call:fail(ErrorSourceStrings.Keys.CurveAnim_RotationTooFast, state, curveAnimComputedFrame.animation)
				return
			end
		end

		v = animFrame
	end
end

function CurveAnimRotationBounded.run(object, p)
	for _, curveAnimComputedFrame in p.curveAnimComputedFrames do
		validateCurveAnimClip(object, curveAnimComputedFrame)
	end
end

return CurveAnimRotationBounded