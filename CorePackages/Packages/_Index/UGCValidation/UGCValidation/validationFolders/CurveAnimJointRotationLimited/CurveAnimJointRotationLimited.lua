local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFIntUGCValidateMaxAnimationFPS = require(Package.flags.getFIntUGCValidateMaxAnimationFPS)

local GetFStringUGCValidateMaxJointRotationPerPart = require(script.Parent.GetFStringUGCValidateMaxJointRotationPerPart)

local CurveAnimJointRotationLimited = {}

CurveAnimJointRotationLimited.categories = { ValidationEnums.UploadCategory.ANIMATION }
CurveAnimJointRotationLimited.requiredData = {
	ValidationEnums.SharedDataMember.curveAnimations,
	ValidationEnums.SharedDataMember.curveAnimComputedFrames,
}
CurveAnimJointRotationLimited.expectedFailures = {}
CurveAnimJointRotationLimited.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

local function validateCurveAnimClip(call, curveAnimComputedFrame)
	local fullName = curveAnimComputedFrame.animation and curveAnimComputedFrame.animation:GetFullName()
	local animLength = curveAnimComputedFrame.animLength
	local tracks = curveAnimComputedFrame.tracks
	local interval = 1 / getFIntUGCValidateMaxAnimationFPS()

	local maxRotations = {}

	for k, track in tracks do
		if not track.rot then
			continue
		end

		local bodyPart = tostring(k)

		if not maxRotations[bodyPart] then
			maxRotations[bodyPart] = GetFStringUGCValidateMaxJointRotationPerPart.asNumber(bodyPart)
		end
		local maxRotation = maxRotations[bodyPart]

		local sum = 0
		while sum <= animLength do
			local rotationAtTime = track.rot:GetRotationAtTime(sum)
			local _, angle = rotationAtTime:ToAxisAngle()
			local absoluteAngle = math.deg(math.abs(angle))

			if absoluteAngle > maxRotation then
				local state = {
					time = string.format("%.2f", sum),
					bodyPart = bodyPart,
					rotation = string.format("%.2f", absoluteAngle),
					maxRotation = tostring(maxRotation),
				}
				if fullName then
					state.animationName = fullName
				end
				call:fail(
					ErrorSourceStrings.Keys.CurveAnim_JointRotationExceeded,
					state,
					curveAnimComputedFrame.animation
				)
				return
			end

			sum += interval
		end

		if animLength >= 0 then
			local rotationAtTime = track.rot:GetRotationAtTime(animLength)
			local _, angle = rotationAtTime:ToAxisAngle()
			local absoluteAngle = math.deg(math.abs(angle))

			if maxRotation < absoluteAngle then
				local state = {
					time = string.format("%.2f", animLength),
					bodyPart = bodyPart,
					rotation = string.format("%.2f", absoluteAngle),
					maxRotation = tostring(maxRotation),
				}
				if fullName then
					state.animationName = fullName
				end
				call:fail(
					ErrorSourceStrings.Keys.CurveAnim_JointRotationExceeded,
					state,
					curveAnimComputedFrame.animation
				)
				return
			end
		end
	end
end

function CurveAnimJointRotationLimited.run(object, p)
	for _, curveAnimComputedFrame in p.curveAnimComputedFrames do
		validateCurveAnimClip(object, curveAnimComputedFrame)
	end
end

return CurveAnimJointRotationLimited