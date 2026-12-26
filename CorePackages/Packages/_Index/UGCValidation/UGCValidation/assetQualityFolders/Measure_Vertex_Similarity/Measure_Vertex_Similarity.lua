local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local getFFlagUGCValidateAQMeshQualityBlockUpload = require(Package.flags.getFFlagUGCValidateAQMeshQualityBlockUpload)

local set = {
	[ValidationEnums.UploadCategory.FULL_BODY] = true,
	[ValidationEnums.UploadCategory.DYNAMIC_HEAD] = true,
}

local threshold = game:DefineFastInt("UGCValidationVertexSimilarityMaxPercent", 30)

local MeasureVertexSimilarity = {}

MeasureVertexSimilarity.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.FULL_BODY,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
MeasureVertexSimilarity.fflag = require(Package.flags.getFFlagUGCValidateAQMeshQuality)

function MeasureVertexSimilarity.run(call, p)
	local measure_Vertex_Similarity = p.aqsSummaryData.Measure_Vertex_Similarity
	local v = getFFlagUGCValidateAQMeshQualityBlockUpload() and set[p.uploadCategory]
	if measure_Vertex_Similarity == nil then
		if v then
			error("Measure_Vertex_Similarity: AQS summary data is nil")
		else
			call:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Vertex_Similarity" })
		end

		return
	end

	local scaledThreshold = threshold / 100

	for partName, v2 in measure_Vertex_Similarity do
		if partName ~= "measurement_score" then
			if v2 == nil or v2.similar_vertex_percent == nil then
				call:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Vertex_Similarity" })
				return
			end

			local similar_vertex_percent = tonumber(v2.similar_vertex_percent) or 0
			if similar_vertex_percent > scaledThreshold then
				local v3 = {
					partName = partName,
					similar_vertex_percent = string.format("%.2f", similar_vertex_percent * 100),
					threshold = tostring(threshold),
				}
				if v then
					call:fail(ErrorSourceStrings.Keys.AQSWarn_VertexSimilarity, v3)
				else
					call:warn(ErrorSourceStrings.Keys.AQSWarn_VertexSimilarity, v3)
				end
			end
		end
	end
end

return MeasureVertexSimilarity