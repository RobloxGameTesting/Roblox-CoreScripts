local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local getFFlagUGCValidateAQMeshQualityBlockUpload = require(Package.flags.getFFlagUGCValidateAQMeshQualityBlockUpload)

local max_disconnected_components = game:DefineFastInt("UGCValidationMeshIslandVolumeMaxComponents", 10)

local MeasureMeshIslandVolume = {}

MeasureMeshIslandVolume.categories = {
	ValidationEnums.UploadCategory.FULL_BODY,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
MeasureMeshIslandVolume.fflag = require(Package.flags.getFFlagUGCValidateAQMeshIslandVolume)

function MeasureMeshIslandVolume.run(call, p)
	local measure_Mesh_Island_Volume = p.aqsSummaryData.Measure_Mesh_Island_Volume
	if measure_Mesh_Island_Volume == nil then
		if getFFlagUGCValidateAQMeshQualityBlockUpload() then
			error("Measure_Mesh_Island_Volume: AQS summary data is nil")
		else
			call:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Mesh_Island_Volume" })
		end

		return
	end
	for partName, v in measure_Mesh_Island_Volume do
		if partName ~= "measurement_score" then
			if v == nil or v.score == nil then
				call:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Mesh_Island_Volume" })
				return
			end

			local num_disconnected_components = tonumber(v.num_disconnected_components) or 0
			if num_disconnected_components > max_disconnected_components then
				local v2 = {
					partName = partName,
					num_disconnected_components = tostring(num_disconnected_components),
					max_disconnected_components = tostring(max_disconnected_components),
				}
				if getFFlagUGCValidateAQMeshQualityBlockUpload() then
					call:fail(ErrorSourceStrings.Keys.AQSFail_TooManyDisconnectedComponents, v2)
				else
					call:warn(ErrorSourceStrings.Keys.AQSFail_TooManyDisconnectedComponents, v2)
				end
			end

			if tonumber(v.score) ~= 100 then
				local v2 = {
					partName = partName,
					num_small_volume_islands = v.num_small_volume_islands or "unknown",
					num_disconnected_components = v.num_disconnected_components or "unknown",
				}
				if getFFlagUGCValidateAQMeshQualityBlockUpload() then
					call:fail(ErrorSourceStrings.Keys.AQSWarn_MeshIslandVolume, v2)
				else
					call:warn(ErrorSourceStrings.Keys.AQSWarn_MeshIslandVolume, v2)
				end
			end
		end
	end
end

return MeasureMeshIslandVolume