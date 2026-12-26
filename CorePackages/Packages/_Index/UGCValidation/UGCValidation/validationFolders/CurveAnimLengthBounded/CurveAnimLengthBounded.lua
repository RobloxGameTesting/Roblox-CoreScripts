local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local GetFStringUGCValidateCurveAnimationMinLength = require(Package.flags.GetFStringUGCValidateCurveAnimationMinLength)
local GetFStringUGCValidationMaxAnimationLength = require(Package.flags.GetFStringUGCValidationMaxAnimationLength)

local getEngineFeatureEngineUGCValidateEmoteAnimationExport = require(Package.flags.getEngineFeatureEngineUGCValidateEmoteAnimationExport)
local getFFlagUGCValidateAQEmoteDuration = require(Package.flags.getFFlagUGCValidateAQEmoteDuration)

local CurveAnimLengthBounded = {}

local fFlagUGCValidateAQEmoteDuration = getEngineFeatureEngineUGCValidateEmoteAnimationExport()
	and getFFlagUGCValidateAQEmoteDuration()

CurveAnimLengthBounded.categories = {}
if not fFlagUGCValidateAQEmoteDuration then
	table.insert(CurveAnimLengthBounded.categories, ValidationEnums.UploadCategory.EMOTE_ANIMATION)
end
table.insert(CurveAnimLengthBounded.categories, ValidationEnums.UploadCategory.ANIMATION)
CurveAnimLengthBounded.requiredData = {
	ValidationEnums.SharedDataMember.curveAnimations,
	ValidationEnums.SharedDataMember.curveAnimComputedFrames,
}
CurveAnimLengthBounded.expectedFailures = {}
CurveAnimLengthBounded.prereqTests = { ValidationEnums.ValidationModule.CurveAnimDataAvailable }

local function validateCurveAnimClip(call, curveAnimComputedFrame)
	local fullName = curveAnimComputedFrame.animation and curveAnimComputedFrame.animation:GetFullName()
	local animLength = curveAnimComputedFrame.animLength

	local minLength = GetFStringUGCValidateCurveAnimationMinLength.asNumber()

	if animLength <= minLength or animLength > GetFStringUGCValidationMaxAnimationLength.asNumber() then
		local state = {
			minLength = tostring(minLength),
			maxLength = GetFStringUGCValidationMaxAnimationLength.asString(),
		}
		if fullName then
			state.animationName = fullName
		end
		call:fail(ErrorSourceStrings.Keys.CurveAnim_InvalidLength, state, curveAnimComputedFrame.animation)
	end
end

function CurveAnimLengthBounded.run(object, p)
	for _, curveAnimComputedFrame in p.curveAnimComputedFrames do
		validateCurveAnimClip(object, curveAnimComputedFrame)
	end
end

return CurveAnimLengthBounded