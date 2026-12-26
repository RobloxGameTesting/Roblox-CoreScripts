local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local defineFastInt = game:DefineFastInt("UGCValidationCageMeshDistanceMaxCageMeshDistanceAvatar", 60)
local defineFastInt2 = game:DefineFastInt("UGCValidationCageMeshDistanceMaxNegativeSDFThresholdAvatar", 30)

local getFFlagUGCValidateAQScoreWarnings = require(Package.flags.getFFlagUGCValidateAQScoreWarnings)

local MeasureCageMeshDistanceAvatar = {}

MeasureCageMeshDistanceAvatar.categories = { ValidationEnums.UploadCategory.FULL_BODY }

function MeasureCageMeshDistanceAvatar.run(call, p)
	local full_body_cage = p.aqsSummaryData.Measure_Cage_Mesh_Distance_Avatar.full_body_cage
	if full_body_cage == nil or full_body_cage.max_distance == nil or full_body_cage.negative_sdf_percent == nil then
		error("Measure_Cage_Mesh_Distance_Avatar: AQS summary missing required fields")
	else
		if tonumber(full_body_cage.max_distance) > defineFastInt / 100 then
			call:fail(ErrorSourceStrings.Keys.MeasureCageMeshDistanceAvatar_CageTooFar, {
				max_sdf = tonumber(full_body_cage.max_distance),
				max_sdf_threshold = defineFastInt / 100,
			})
		end
		if tonumber(full_body_cage.negative_sdf_percent) * 100 > defineFastInt2 then
			call:fail(ErrorSourceStrings.Keys.MeasureCageMeshDistanceAvatar_CageInsideMesh, {
				negtiveSDFPercent = string.format("%.2f", tonumber(full_body_cage.negative_sdf_percent) * 100),
			})
		end
		if
			getFFlagUGCValidateAQScoreWarnings()
			and full_body_cage.score ~= nil
			and tonumber(full_body_cage.score) ~= 100
		then
			call:warn(ErrorSourceStrings.Keys.AQSWarn_CageMeshDistanceAvatar, {
				max_distance = full_body_cage.max_distance or "unknown",
				negative_sdf_percent = string.format("%.2f", (tonumber(full_body_cage.negative_sdf_percent) or 0) * 100),
			})
		end
	end
end

return MeasureCageMeshDistanceAvatar