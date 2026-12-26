local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local getFFlagUGCValidateAQScoreWarnings = require(Package.flags.getFFlagUGCValidateAQScoreWarnings)
local getFFlagUGCValidateLCCageUVScoreCheck = require(Package.flags.getFFlagUGCValidateLCCageUVScoreCheck)

local defineFastInt = game:DefineFastInt("UGCValidateLCCagingIncorrectUVThreshold", 100)
local defineFastInt2 = game:DefineFastInt("UGCValidateLCCageUVMinScore", 90)

local MeasureCageUV = {}

MeasureCageUV.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
}

local cage_names = {
	"Handle_InnerCage",
	"Handle_OuterCage",
}

function MeasureCageUV.run(call, p)
	local measure_Cage_UV = p.aqsSummaryData.Measure_Cage_UV
	if measure_Cage_UV == nil then
		error("Measure_Cage_UV: AQS summary data is nil")
	end

	local flag = p.uploadCategory == ValidationEnums.UploadCategory.EYEBROW_EYELASH
	local v = getFFlagUGCValidateLCCageUVScoreCheck() and not flag
	for _, cage_name in cage_names do
		if measure_Cage_UV[cage_name] == nil or measure_Cage_UV[cage_name].incorrect_uv_count == nil then
			error("Measure_Cage_UV: AQS summary missing required fields for cage " .. cage_name)
		else
			local score = measure_Cage_UV[cage_name].score
			local v2 = if score ~= nil then tonumber(score) else nil
			local incorrect_uv_count = tonumber(measure_Cage_UV[cage_name].incorrect_uv_count) or 0
			local unreferenced_vertex_count = measure_Cage_UV[cage_name].unreferenced_vertex_count or "0"
			local non_template_uv_count = measure_Cage_UV[cage_name].non_template_uv_count or "0"
			local unmatched_template_count = measure_Cage_UV[cage_name].unmatched_template_count or "0"
			local duplicate_mapping_count = measure_Cage_UV[cage_name].duplicate_mapping_count or "0"

			if v then
				if v2 == nil then
					error("Measure_Cage_UV: AQS summary missing score for cage " .. cage_name)
				elseif v2 < defineFastInt2 then
					call:fail(ErrorSourceStrings.Keys.AQSFail_CageUV, {
						cage_name = cage_name,
						incorrect_uv_count = tostring(incorrect_uv_count),
						unreferenced_vertex_count = unreferenced_vertex_count,
						non_template_uv_count = non_template_uv_count,
						unmatched_template_count = unmatched_template_count,
						duplicate_mapping_count = duplicate_mapping_count,
					})
				elseif getFFlagUGCValidateAQScoreWarnings() and v2 ~= 100 then
					call:warn(ErrorSourceStrings.Keys.AQSWarn_CageUV, {
						cage_name = cage_name,
						incorrect_uv_count = tostring(incorrect_uv_count),
						unreferenced_vertex_count = unreferenced_vertex_count,
						non_template_uv_count = non_template_uv_count,
						unmatched_template_count = unmatched_template_count,
						duplicate_mapping_count = duplicate_mapping_count,
					})
				end
			else
				if incorrect_uv_count > defineFastInt then
					call:fail(ErrorSourceStrings.Keys.MeasureCageUV, {
						cage_name = cage_name,
						incorrect_uv_count = incorrect_uv_count,
					})
				end
				if getFFlagUGCValidateAQScoreWarnings() and not flag and v2 ~= nil and v2 ~= 100 then
					call:warn(ErrorSourceStrings.Keys.AQSWarn_CageUV, {
						cage_name = cage_name,
						incorrect_uv_count = tostring(incorrect_uv_count),
						unreferenced_vertex_count = unreferenced_vertex_count,
						non_template_uv_count = non_template_uv_count,
						unmatched_template_count = unmatched_template_count,
						duplicate_mapping_count = duplicate_mapping_count,
					})
				end
			end
		end
	end
end

return MeasureCageUV