local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local MeasureMeshWatertight = {}

MeasureMeshWatertight.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.FULL_BODY,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
}
MeasureMeshWatertight.fflag = require(Package.flags.getFFlagUGCValidateAQMeshQuality)

function MeasureMeshWatertight.run(object, p)
	local measure_Mesh_Watertight = p.aqsSummaryData.Measure_Mesh_Watertight
	if measure_Mesh_Watertight == nil then
		object:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Mesh_Watertight" })
		return
	end
	local partNameSet = { Head = true, Head_Geo = true, Head_OuterCage = true }
	for partName, v in measure_Mesh_Watertight do
		if partName ~= "measurement_score" then
			if v == nil or v.boundary_edges_percent == nil then
				object:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Mesh_Watertight" })
				return
			end
			if not partNameSet[partName] and (tonumber(v.boundary_edges_percent) or 0) > 0 then
				object:warn(ErrorSourceStrings.Keys.AQSWarn_MeshNotWatertight, {
					partName = partName,
					boundary_edges_percent = string.format(
						"%.2f",
						(tonumber(v.boundary_edges_percent) or 0) * 100
					),
				})
			end
		end
	end
end

return MeasureMeshWatertight