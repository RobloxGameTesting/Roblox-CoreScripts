local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local getFFlagUGCValidateAQMeshQualityBlockUpload = require(Package.flags.getFFlagUGCValidateAQMeshQualityBlockUpload)

local MeasureUVBound = {}

MeasureUVBound.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.FULL_BODY,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
MeasureUVBound.fflag = require(Package.flags.getFFlagUGCValidateAQMeshQuality)

function MeasureUVBound.run(call, p)
	local measure_UV_Bound = p.aqsSummaryData.Measure_UV_Bound
	if measure_UV_Bound == nil then
		if getFFlagUGCValidateAQMeshQualityBlockUpload() then
			error("Measure_UV_Bound: AQS summary data is nil")
		else
			call:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_UV_Bound" })
		end

		return
	end
	for partName, v in measure_UV_Bound do
		if partName ~= "measurement_score" then
			if v == nil or v.score == nil then
				call:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_UV_Bound" })
				return
			end
			if tonumber(v.score) ~= 100 then
				local v2 = {
					partName = partName,
					uv_outside_bound_vert_percent = string.format(
						"%.2f",
						(tonumber(v.uv_outside_bound_vert_percent) or 0) * 100
					),
				}
				if getFFlagUGCValidateAQMeshQualityBlockUpload() then
					call:fail(ErrorSourceStrings.Keys.AQSWarn_UVBound, v2)
				else
					call:warn(ErrorSourceStrings.Keys.AQSWarn_UVBound, v2)
				end
			end
		end
	end
end

return MeasureUVBound