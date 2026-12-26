local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local readAQSummaryNumber = require(Package.util.readAQSummaryNumber)

local getFFlagUGCValidateAQDynamicHeadMLHybrid = require(Package.flags.getFFlagUGCValidateAQDynamicHeadMLHybrid)

local getFFlagUGCValidateAQDynamicHeadMLHybridShadow = require(Package.flags.getFFlagUGCValidateAQDynamicHeadMLHybridShadow)

local getFFlagUGCValidateAQDynamicHeadMLHybridNewFacsMessages = require(Package.flags.getFFlagUGCValidateAQDynamicHeadMLHybridNewFacsMessages)

local getFFlagUGCValidateAQDynamicHeadMLHybridWarnings = require(Package.flags.getFFlagUGCValidateAQDynamicHeadMLHybridWarnings)

local getFIntUGCValidationDynamicHeadMLEyesMinScorePerMillion = require(Package.flags.getFIntUGCValidationDynamicHeadMLEyesMinScorePerMillion)

local getFIntUGCValidationDynamicHeadMLMouthMinScorePerMillion = require(Package.flags.getFIntUGCValidationDynamicHeadMLMouthMinScorePerMillion)

local getFIntUGCValidationDynamicHeadMLAnimationMinScorePerMillion = require(Package.flags.getFIntUGCValidationDynamicHeadMLAnimationMinScorePerMillion)

local getFIntUGCValidationDynamicHeadMinimumQualityPercent = require(Package.flags.getFIntUGCValidationDynamicHeadMinimumQualityPercent)

local v = {
	step2a_left_eye_landmark_valid = ErrorSourceStrings.Keys.DynamicHeadCageMisalignedLeftEye,
	step2a_right_eye_landmark_valid = ErrorSourceStrings.Keys.DynamicHeadCageMisalignedRightEye,
	step2a_mouth_landmark_valid = ErrorSourceStrings.Keys.DynamicHeadCageMisalignedMouth,
}

local v2 = {
	step2b_deformation_left_eye_close = ErrorSourceStrings.Keys.DynamicHeadLeftEyeNotClose,
	step2b_deformation_right_eye_close = ErrorSourceStrings.Keys.DynamicHeadRightEyeNotClose,
	step2b_deformation_mouth_open = ErrorSourceStrings.Keys.DynamicHeadMouthNotOpen,
	step2b_deformation_happy = ErrorSourceStrings.Keys.DynamicHeadHappyNotShown,
	step2b_deformation_sad = ErrorSourceStrings.Keys.DynamicHeadSadNotShown,
}

local v3 = {
	step2b_deformation_left_eye_close = ErrorSourceStrings.Keys.FacsDeformation_LeftEyeNotClose,
	step2b_deformation_right_eye_close = ErrorSourceStrings.Keys.FacsDeformation_RightEyeNotClose,
	step2b_deformation_mouth_open = ErrorSourceStrings.Keys.FacsDeformation_MouthNotOpen,
	step2b_deformation_happy = ErrorSourceStrings.Keys.FacsDeformation_HappyNotShown,
	step2b_deformation_sad = ErrorSourceStrings.Keys.FacsDeformation_SadNotShown,
}

local MeasureDynamicHeadMLHybrid = {}

MeasureDynamicHeadMLHybrid.categories = { ValidationEnums.UploadCategory.DYNAMIC_HEAD }

MeasureDynamicHeadMLHybrid.fflag = getFFlagUGCValidateAQDynamicHeadMLHybrid
MeasureDynamicHeadMLHybrid.shadowFlag = getFFlagUGCValidateAQDynamicHeadMLHybridShadow

MeasureDynamicHeadMLHybrid.knownAqsUserErrors = {
	MISSING_CAGE_INFO = ErrorSourceStrings.Keys.DynamicHeadMISSINGCAGE,
	NO_FACS = ErrorSourceStrings.Keys.DynamicHeadNOFACS,
}

local function requireStageCompleted(dict, p: string) -- 4 equivalent calls inferred from this helper
	local entry = dict[`{p}_status`]
	if entry ~= "completed" then
		error(
			`Measure_Dynamic_Head_ML_Hybrid: {p} is {tostring(entry)}, expected completed. `
				.. "A threshold here may be looser than the asset-quality cutoff."
		)
	end
end

local function meetsPerMillionCutoff(p: number, minScorePerMillion: number): boolean -- 3 equivalent calls inferred from this helper
	return p >= minScorePerMillion / 1_000_000
end

local function checkFacialFeatures(call, p)
	requireStageCompleted(p, "step1") -- inferred equivalent call
	local flag = true

	if not meetsPerMillionCutoff( -- inferred equivalent call
		readAQSummaryNumber(p, "step1_has_eyes_score", "Measure_Dynamic_Head_ML_Hybrid", 0, 1),
		getFIntUGCValidationDynamicHeadMLEyesMinScorePerMillion()
	) then
		call:fail(ErrorSourceStrings.Keys.FacialFeaturePresence_EyesMissing)
		flag = false
	end

	if not meetsPerMillionCutoff( -- inferred equivalent call
		readAQSummaryNumber(p, "step1_has_mouth_score", "Measure_Dynamic_Head_ML_Hybrid", 0, 1),
		getFIntUGCValidationDynamicHeadMLMouthMinScorePerMillion()
	) then
		call:fail(ErrorSourceStrings.Keys.FacialFeaturePresence_MouthMissing)
		flag = false
	end

	return flag
end

local function checkCageLandmarks(call, kinds)
	requireStageCompleted(kinds, "step2a") -- inferred equivalent call
	local flag = true

	for k, v4 in v do
		local kind = kinds[k]
		if kind == "0" then
			call:fail(v4)
			flag = false
		elseif kind ~= "1" then
			error(`Measure_Dynamic_Head_ML_Hybrid: {k} is not "1" or "0": {tostring(kind)}`)
		end
	end

	return flag
end

local function checkFacsDeformation(call, p)
	requireStageCompleted(p, "step2b") -- inferred equivalent call
	local flag = true

	local v = getFIntUGCValidationDynamicHeadMinimumQualityPercent() / 100
	local v4 = if getFFlagUGCValidateAQDynamicHeadMLHybridNewFacsMessages() then v3 else v2

	for k, v5 in v4 do
		if readAQSummaryNumber(p, k, "Measure_Dynamic_Head_ML_Hybrid") <= v then
			call:fail(v5)
			flag = false
		end
	end

	return flag
end

local function checkAnimationQuality(call, p): boolean
	requireStageCompleted(p, "step3") -- inferred equivalent call

	if not meetsPerMillionCutoff( -- inferred equivalent call
		readAQSummaryNumber(p, "step3_animation_pass_score", "Measure_Dynamic_Head_ML_Hybrid", 0, 1),
		getFIntUGCValidationDynamicHeadMLAnimationMinScorePerMillion()
	) then
		call:fail(ErrorSourceStrings.Keys.RenderedAnimation_RequiredExpressionsMissing)
		return false
	end

	return true
end

local function warnExpressionQuality(object, p)
	if p.step2b_status ~= "completed" or p.score == nil or tonumber(p.score) == 100 then
		return
	end

	local function formatMetric(key: string): string -- 5 equivalent calls inferred from this helper
		return string.format("%.2f", tonumber(p[key]) or 0)
	end
	object:warn(ErrorSourceStrings.Keys.AQSWarn_DynamicHead, {
		left_eye_close = formatMetric("step2b_deformation_left_eye_close"), -- inferred equivalent call
		right_eye_close = formatMetric("step2b_deformation_right_eye_close"), -- inferred equivalent call
		mouth_open = formatMetric("step2b_deformation_mouth_open"), -- inferred equivalent call
		is_happy = formatMetric("step2b_deformation_happy"), -- inferred equivalent call
		is_sad = formatMetric("step2b_deformation_sad"), -- inferred equivalent call
	})
end

local list = {
	checkFacialFeatures,
	checkCageLandmarks,
	checkFacsDeformation,
	checkAnimationQuality,
}

function MeasureDynamicHeadMLHybrid.run(object, p)
	local measure_Dynamic_Head_ML_Hybrid = p.aqsSummaryData.Measure_Dynamic_Head_ML_Hybrid
	if measure_Dynamic_Head_ML_Hybrid == nil then
		error("Measure_Dynamic_Head_ML_Hybrid: missing AQS summary data")
	end

	local count = 0
	for k, v in measure_Dynamic_Head_ML_Hybrid do
		if k == "measurement_score" then
			continue
		end
		count += 1

		for _, item in list do
			if not item(object, v) then
				break
			end
		end

		if getFFlagUGCValidateAQDynamicHeadMLHybridWarnings() then
			warnExpressionQuality(object, v)
		end
	end

	if count == 0 then
		error("Measure_Dynamic_Head_ML_Hybrid: AQS summary has no head mesh")
	end
end

return MeasureDynamicHeadMLHybrid