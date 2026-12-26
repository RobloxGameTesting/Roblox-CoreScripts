local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local getFFlagUGCValidateAQMeshQualityBlockUpload = require(Package.flags.getFFlagUGCValidateAQMeshQualityBlockUpload)

local set = {
	[ValidationEnums.UploadCategory.FULL_BODY] = true,
	[ValidationEnums.UploadCategory.DYNAMIC_HEAD] = true,
}

local threshold = game:DefineFastInt("UGCValidationTriangleIntersectionMaxPercent", 20)

local MeasureTriangleIntersection = {}

MeasureTriangleIntersection.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.FULL_BODY,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
MeasureTriangleIntersection.fflag = require(Package.flags.getFFlagUGCValidateAQMeshQuality)

function MeasureTriangleIntersection.run(call, p)
	local measure_Triangle_Intersection = p.aqsSummaryData.Measure_Triangle_Intersection
	local v = getFFlagUGCValidateAQMeshQualityBlockUpload() and set[p.uploadCategory]
	if measure_Triangle_Intersection == nil then
		if v then
			error("Measure_Triangle_Intersection: AQS summary data is nil")
		else
			call:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Triangle_Intersection" })
		end

		return
	end

	local scaledThreshold = threshold / 100

	for partName, v2 in measure_Triangle_Intersection do
		if partName ~= "measurement_score" then
			if v2 == nil or v2.intersecting_tri_face_percent == nil then
				call:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, {
					measureName = "Measure_Triangle_Intersection",
				})
				return
			end

			local intersecting_tri_face_percent = tonumber(v2.intersecting_tri_face_percent) or 0
			if intersecting_tri_face_percent > scaledThreshold then
				local v3 = {
					partName = partName,
					intersecting_tri_face_percent = string.format("%.2f", intersecting_tri_face_percent * 100),
					threshold = tostring(threshold),
				}
				if v then
					call:fail(ErrorSourceStrings.Keys.AQSWarn_TriangleIntersection, v3)
				else
					call:warn(ErrorSourceStrings.Keys.AQSWarn_TriangleIntersection, v3)
				end
			end
		end
	end
end

return MeasureTriangleIntersection