local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFIntUGCValidationDynamicHeadMinimumQualityPercent = require(Package.flags.getFIntUGCValidationDynamicHeadMinimumQualityPercent)

local getFFlagUGCValidateAQScoreWarnings = require(Package.flags.getFFlagUGCValidateAQScoreWarnings)
local getFFlagUGCValidateAQDisableLegacyDynamicHead = require(Package.flags.getFFlagUGCValidateAQDisableLegacyDynamicHead)
local getFFlagUGCValidationShadowIsDynamicHead = require(Package.flags.getFFlagUGCValidationShadowIsDynamicHead)

local MeasureDynamicHead = {}

MeasureDynamicHead.categories = { ValidationEnums.UploadCategory.DYNAMIC_HEAD }

function MeasureDynamicHead.fflag(): boolean
	return not getFFlagUGCValidateAQDisableLegacyDynamicHead()
end
function MeasureDynamicHead.shadowFlag()
	return getFFlagUGCValidationShadowIsDynamicHead() and not getFFlagUGCValidateAQDisableLegacyDynamicHead()
end

MeasureDynamicHead.knownAqsUserErrors = {
	INVALID_LANDMARKS = ErrorSourceStrings.Keys.DynamicHeadCageMisaligned,
	NO_FACS = ErrorSourceStrings.Keys.DynamicHeadNOFACS,
	MISSING_CAGE_INFO = ErrorSourceStrings.Keys.DynamicHeadMISSINGCAGE,
}

local v = {
	left_eye_close = ErrorSourceStrings.Keys.DynamicHeadLeftEyeNotClose,
	right_eye_close = ErrorSourceStrings.Keys.DynamicHeadRightEyeNotClose,
	mouth_open = ErrorSourceStrings.Keys.DynamicHeadMouthNotOpen,
	is_happy = ErrorSourceStrings.Keys.DynamicHeadHappyNotShown,
	is_sad = ErrorSourceStrings.Keys.DynamicHeadSadNotShown,
}

function MeasureDynamicHead.run(call, p)
	local head = p.aqsSummaryData.Measure_Dynamic_Head.Head or p.aqsSummaryData.Measure_Dynamic_Head.Head_Geo

	if head == nil then
		error("Measure_Dynamic_Head: AQS summary missing required fields")
	else
		for k, v2 in v do
			if head[k] ~= nil and tonumber(head[k]) <= getFIntUGCValidationDynamicHeadMinimumQualityPercent() / 100 then
				call:fail(v2)
			end
		end

		if getFFlagUGCValidateAQScoreWarnings() and head.score ~= nil and tonumber(head.score) ~= 100 then
			call:warn(ErrorSourceStrings.Keys.AQSWarn_DynamicHead, {
				left_eye_close = string.format("%.2f", tonumber(head.left_eye_close) or 0),
				right_eye_close = string.format("%.2f", tonumber(head.right_eye_close) or 0),
				mouth_open = string.format("%.2f", tonumber(head.mouth_open) or 0),
				is_happy = string.format("%.2f", tonumber(head.is_happy) or 0),
				is_sad = string.format("%.2f", tonumber(head.is_sad) or 0),
			})
		end
	end
end

return MeasureDynamicHead