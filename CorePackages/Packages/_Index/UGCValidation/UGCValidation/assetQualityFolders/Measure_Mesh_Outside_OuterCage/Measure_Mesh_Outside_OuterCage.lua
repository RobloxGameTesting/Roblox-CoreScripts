local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFFlagUGCValidateAQScoreWarnings = require(Package.flags.getFFlagUGCValidateAQScoreWarnings)

local defineFastInt = game:DefineFastInt("UGCValidateRenderMeshOutsideOuterCageMeshThreshold", 65)

local MeasureMeshOutsideOuterCage = {}

MeasureMeshOutsideOuterCage.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
}

function MeasureMeshOutsideOuterCage.run(call, p)
	local handle = p.aqsSummaryData.Measure_Mesh_Outside_OuterCage.Handle
	local mesh_outside_outer_cage_percent = handle and tonumber(handle.mesh_outside_outer_cage_percent)
	if mesh_outside_outer_cage_percent == nil then
		error("Measure_Mesh_Outside_OuterCage: AQS summary missing required fields")
	else
		if mesh_outside_outer_cage_percent * 100 > defineFastInt then
			call:fail(ErrorSourceStrings.Keys.MeasureMeshOutsideOuterCage, {
				mesh_outside_outer_cage_percent = string.format("%.2f", mesh_outside_outer_cage_percent * 100),
			})
		end
		if getFFlagUGCValidateAQScoreWarnings() and handle.score ~= nil and tonumber(handle.score) ~= 100 then
			call:warn(ErrorSourceStrings.Keys.AQSWarn_MeshOutsideOuterCage, {
				mesh_outside_outer_cage_percent = string.format(
					"%.2f",
					(tonumber(handle.mesh_outside_outer_cage_percent) or 0) * 100
				),
			})
		end
	end
end

return MeasureMeshOutsideOuterCage