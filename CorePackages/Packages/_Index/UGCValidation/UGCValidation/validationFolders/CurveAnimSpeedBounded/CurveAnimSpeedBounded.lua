local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local GetFStringUGCValidationMaxAnimationDeltas = require(Package.flags.GetFStringUGCValidationMaxAnimationDeltas)
local getFIntUGCValidateMaxAnimationFPS = require(Package.flags.getFIntUGCValidateMaxAnimationFPS)
local CurveAnimSpeedBounded = {}

CurveAnimSpeedBounded.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimSpeedBounded.requiredData = {
	ValidationEnums.SharedDataMember.curveAnimations,
	ValidationEnums.SharedDataMember.curveAnimComputedFrames,
}
CurveAnimSpeedBounded.expectedFailures = {}
CurveAnimSpeedBounded.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

local function validateCurveAnimClip(call, curveAnimComputedFrame)
	local fullName = curveAnimComputedFrame.animation and curveAnimComputedFrame.animation:GetFullName()
	local animFrames = curveAnimComputedFrame.animFrames
	local interval = 1 / getFIntUGCValidateMaxAnimationFPS()

	local v = interval / (1 / 30)
	local maxDistance = GetFStringUGCValidationMaxAnimationDeltas.asNumber() * v

	local v2 = GetFStringUGCValidationMaxAnimationDeltas.asNumber() * 30

	local v3 = {}
	for i, animFrame in animFrames do
		for bodyPart, v4 in animFrame do
			local entry = v3[bodyPart]
			if not entry then
				continue
			end

			local distance = (v4.Position - entry.Position).Magnitude
			if distance > maxDistance then
				local product = (i - 1) * interval
				local v5 = distance / v * 30

				local state = {
					time = string.format("%.2f", product),
					bodyPart = bodyPart,
					speed = string.format("%.2f", v5),
					maxSpeed = string.format("%.2f", v2),
				}
				if fullName then
					state.animationName = fullName
				end
				call:fail(ErrorSourceStrings.Keys.CurveAnim_SpeedTooFast, state, curveAnimComputedFrame.animation)
				return
			end
		end

		v3 = animFrame
	end
end

function CurveAnimSpeedBounded.run(object, p)
	for _, curveAnimComputedFrame in p.curveAnimComputedFrames do
		validateCurveAnimClip(object, curveAnimComputedFrame)
	end
end

return CurveAnimSpeedBounded