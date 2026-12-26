local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local MeasureMeshManifold = {}

MeasureMeshManifold.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.FULL_BODY,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
MeasureMeshManifold.fflag = require(Package.flags.getFFlagUGCValidateAQMeshQuality)

function MeasureMeshManifold.run(object, p)
	local measure_Mesh_Manifold = p.aqsSummaryData.Measure_Mesh_Manifold
	if measure_Mesh_Manifold == nil then
		object:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Mesh_Manifold" })
		return
	end
	for partName, v in measure_Mesh_Manifold do
		if partName ~= "measurement_score" then
			if v == nil or v.score == nil then
				object:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Mesh_Manifold" })
				return
			end
			if tonumber(v.score) ~= 100 then
				object:warn(ErrorSourceStrings.Keys.AQSWarn_MeshManifold, { partName = partName })
			end
		end
	end
end

return MeasureMeshManifold