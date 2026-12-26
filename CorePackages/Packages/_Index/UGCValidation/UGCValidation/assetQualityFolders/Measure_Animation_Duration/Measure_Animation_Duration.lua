local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local getAQEmotePartData = require(Package.util.getAQEmotePartData)

local getEngineFeatureEngineUGCValidateEmoteAnimationExport = require(Package.flags.getEngineFeatureEngineUGCValidateEmoteAnimationExport)
local getFFlagUGCValidateAQEmoteDuration = require(Package.flags.getFFlagUGCValidateAQEmoteDuration)
local GetFStringUGCValidateCurveAnimationMinLength = require(Package.flags.GetFStringUGCValidateCurveAnimationMinLength)
local GetFStringUGCValidationMaxAnimationLength = require(Package.flags.GetFStringUGCValidationMaxAnimationLength)

local MeasureAnimationDuration = {}
MeasureAnimationDuration.categories = { ValidationEnums.UploadCategory.EMOTE_ANIMATION }

function MeasureAnimationDuration.fflag()
	return getEngineFeatureEngineUGCValidateEmoteAnimationExport() and getFFlagUGCValidateAQEmoteDuration()
end

function MeasureAnimationDuration.run(call, p)
	local result = getAQEmotePartData(p.aqsSummaryData and p.aqsSummaryData.Measure_Animation_Duration)
	if not result or result.duration_seconds == nil then
		error("Can't find Measure_Animation_Duration.duration_seconds")
	end

	local duration_seconds = tonumber(result.duration_seconds) or 0
	local minLength = GetFStringUGCValidateCurveAnimationMinLength.asNumber()
	local maxLength = GetFStringUGCValidationMaxAnimationLength.asNumber()

	if duration_seconds <= minLength then
		call:fail(ErrorSourceStrings.Keys.AQSFail_AnimationTooShort, {
			duration = tostring(duration_seconds),
			minLength = tostring(minLength),
		})
	elseif duration_seconds > maxLength then
		call:fail(ErrorSourceStrings.Keys.AQSFail_AnimationTooLong, {
			duration = tostring(duration_seconds),
			maxLength = tostring(maxLength),
		})
	end
end

return MeasureAnimationDuration