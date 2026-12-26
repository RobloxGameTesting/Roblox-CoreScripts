local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local defineFastInt = game:DefineFastInt("UGCValidationCageMeshDistanceMaxCageMeshDistanceLC", 60)
local defineFastInt2 = game:DefineFastInt("UGCValidationCageMeshDistanceMaxNegativeSDFThresholdLC", 30)

local getFFlagUGCValidateAQScoreWarnings = require(Package.flags.getFFlagUGCValidateAQScoreWarnings)

local MeasureCageMeshDistance = {}

MeasureCageMeshDistance.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
}

function MeasureCageMeshDistance.run(call, p)
	local handle_OuterCage = p.aqsSummaryData.Measure_Cage_Mesh_Distance.Handle_OuterCage
	if
		handle_OuterCage == nil
		or handle_OuterCage.max_distance == nil
		or handle_OuterCage.negative_sdf_percent == nil
	then
		error("Measure_Cage_Mesh_Distance: AQS summary missing required fields")
	else
		if tonumber(handle_OuterCage.max_distance) > defineFastInt / 100 then
			call:fail(ErrorSourceStrings.Keys.MeasureCageMeshDistance_CageTooFar, {
				max_sdf = tonumber(handle_OuterCage.max_distance),
				max_sdf_threshold = defineFastInt / 100,
			})
		end
		if tonumber(handle_OuterCage.negative_sdf_percent) * 100 > defineFastInt2 then
			call:fail(ErrorSourceStrings.Keys.MeasureCageMeshDistance_CageInsideMesh, {
				negtiveSDFPercent = string.format("%.2f", tonumber(handle_OuterCage.negative_sdf_percent) * 100),
			})
		end
		if
			getFFlagUGCValidateAQScoreWarnings()
			and handle_OuterCage.score ~= nil
			and tonumber(handle_OuterCage.score) ~= 100
		then
			call:warn(ErrorSourceStrings.Keys.AQSWarn_CageMeshDistance, {
				max_distance = handle_OuterCage.max_distance or "unknown",
				negative_sdf_percent = string.format(
					"%.2f",
					(tonumber(handle_OuterCage.negative_sdf_percent) or 0) * 100
				),
			})
		end
	end
end

return MeasureCageMeshDistance