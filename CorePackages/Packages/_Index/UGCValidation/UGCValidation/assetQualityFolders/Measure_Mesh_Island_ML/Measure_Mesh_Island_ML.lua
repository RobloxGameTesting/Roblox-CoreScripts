local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local defineFastInt = game:DefineFastInt("UGCValidationMeshIslandMLMinScore", 9)

local MeasureMeshIslandML = {}

MeasureMeshIslandML.categories = { ValidationEnums.UploadCategory.FULL_BODY }

function MeasureMeshIslandML.run(call, p)
	local measure_Mesh_Island_ML = p.aqsSummaryData.Measure_Mesh_Island_ML
	if measure_Mesh_Island_ML == nil then
		call:err("Measure_Mesh_Island_ML: missing AQS summary data")
		return
	end

	for k, v in measure_Mesh_Island_ML do
		if k == "measurement_score" then
			continue
		end

		if v == nil or v.score == nil then
			call:err("Measure_Mesh_Island_ML: missing score data for " .. tostring(k))
			return
		end

		local score = tonumber(v.score) or 0
		if score < 0 then
			error("Measure_Mesh_Island_ML: received unexpected negative score, possible upstream bug")
		end
		if score < defineFastInt then
			call:fail(ErrorSourceStrings.Keys.AQSFail_MeshIslandML)
		end
	end
end

return MeasureMeshIslandML