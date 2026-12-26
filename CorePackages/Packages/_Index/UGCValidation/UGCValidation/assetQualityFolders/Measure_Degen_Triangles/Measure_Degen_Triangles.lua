local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local getFFlagUGCValidateAQMeshQualityBlockUpload = require(Package.flags.getFFlagUGCValidateAQMeshQualityBlockUpload)

local set = {
	[ValidationEnums.UploadCategory.FULL_BODY] = true,
	[ValidationEnums.UploadCategory.DYNAMIC_HEAD] = true,
}

local MeasureDegenTriangles = {}

MeasureDegenTriangles.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.FULL_BODY,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
MeasureDegenTriangles.fflag = require(Package.flags.getFFlagUGCValidateAQMeshQuality)

function MeasureDegenTriangles.run(call, p)
	local measure_Degen_Triangles = p.aqsSummaryData.Measure_Degen_Triangles
	local v = getFFlagUGCValidateAQMeshQualityBlockUpload() and set[p.uploadCategory]
	if measure_Degen_Triangles == nil then
		if v then
			error("Measure_Degen_Triangles: AQS summary data is nil")
		else
			call:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Degen_Triangles" })
		end

		return
	end
	for partName, measure_Degen_Triangle in measure_Degen_Triangles do
		if partName ~= "measurement_score" then
			if measure_Degen_Triangle == nil or measure_Degen_Triangle.score == nil then
				call:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Degen_Triangles" })
				return
			end
			if tonumber(measure_Degen_Triangle.score) ~= 100 then
				local v2 = {
					partName = partName,
					degenerate_triangle_percent = string.format(
						"%.2f",
						(tonumber(measure_Degen_Triangle.degenerate_triangle_percent) or 0) * 100
					),
				}
				if v then
					call:fail(ErrorSourceStrings.Keys.AQSWarn_DegenTriangles, v2)
				else
					call:warn(ErrorSourceStrings.Keys.AQSWarn_DegenTriangles, v2)
				end
			end
		end
	end
end

return MeasureDegenTriangles