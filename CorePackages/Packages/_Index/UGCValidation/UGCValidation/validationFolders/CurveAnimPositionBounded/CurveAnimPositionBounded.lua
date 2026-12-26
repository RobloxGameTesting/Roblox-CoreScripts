local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local GetFStringUGCValidateMaxAnimationMovementPerPart = require(Package.flags.GetFStringUGCValidateMaxAnimationMovementPerPart)
local CurveAnimPositionBounded = {}

CurveAnimPositionBounded.categories = {
	ValidationEnums.UploadCategory.EMOTE_ANIMATION,
	ValidationEnums.UploadCategory.ANIMATION,
}
CurveAnimPositionBounded.requiredData = {
	ValidationEnums.SharedDataMember.curveAnimations,
	ValidationEnums.SharedDataMember.curveAnimComputedFrames,
}
CurveAnimPositionBounded.expectedFailures = {}
CurveAnimPositionBounded.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

local function validateCurveAnimClip(call, curveAnimComputedFrame)
	local fullName = curveAnimComputedFrame.animation and curveAnimComputedFrame.animation:GetFullName()
	local byBodyPart = {}
	for _, positionMagnitudeFrame in curveAnimComputedFrame.positionMagnitudeFrames do
		for bodyPart, v in positionMagnitudeFrame do
			if bodyPart == Constants.NAMED_R15_BODY_PARTS.LowerTorso then
				continue
			end

			if not byBodyPart[bodyPart] then
				byBodyPart[bodyPart] = GetFStringUGCValidateMaxAnimationMovementPerPart.asNumber(bodyPart)
			end
			if v > byBodyPart[bodyPart] then
				local state = {
					bodyPart = bodyPart,
					maxMovement = tostring(byBodyPart[bodyPart]),
				}
				if fullName then
					state.animationName = fullName
				end
				call:fail(ErrorSourceStrings.Keys.CurveAnim_PositionSeparation, state, curveAnimComputedFrame.animation)
				return
			end
		end
	end
end

function CurveAnimPositionBounded.run(object, p)
	for _, curveAnimComputedFrame in p.curveAnimComputedFrames do
		validateCurveAnimClip(object, curveAnimComputedFrame)
	end
end

return CurveAnimPositionBounded