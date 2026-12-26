local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local defineFastInt = game:DefineFastInt("UGCValidationCageMeshDistanceHeadMaxCageMeshDistance", 60)
local defineFastInt2 = game:DefineFastInt("UGCValidationCageMeshDistanceHeadMaxNegativeSDFThreshold", 30)

local getFFlagUGCValidateAQScoreWarnings = require(Package.flags.getFFlagUGCValidateAQScoreWarnings)

local MeasureCageDistanceHead = {}

MeasureCageDistanceHead.categories = { ValidationEnums.UploadCategory.DYNAMIC_HEAD }
MeasureCageDistanceHead.fflag = require(Package.flags.getFFlagUGCValidateCageMeshDistanceHead)

function MeasureCageDistanceHead.run(call, p)
	local head_OuterCage = p.aqsSummaryData.Measure_Cage_Distance_Head.Head_OuterCage
	if head_OuterCage == nil or head_OuterCage.max_distance == nil or head_OuterCage.negative_sdf_percent == nil then
		error("Measure_Cage_Distance_Head: AQS summary missing required fields")
	else
		if tonumber(head_OuterCage.max_distance) > defineFastInt / 100 then
			call:fail(ErrorSourceStrings.Keys.MeasureCageMeshDistanceHead_CageTooFar, {
				max_sdf = tonumber(head_OuterCage.max_distance),
				max_sdf_threshold = defineFastInt / 100,
			})
		end
		if tonumber(head_OuterCage.negative_sdf_percent) * 100 > defineFastInt2 then
			call:fail(ErrorSourceStrings.Keys.MeasureCageMeshDistanceHead_CageInsideMesh, {
				negtiveSDFPercent = string.format("%.2f", tonumber(head_OuterCage.negative_sdf_percent) * 100),
			})
		end
		if
			getFFlagUGCValidateAQScoreWarnings()
			and head_OuterCage.score ~= nil
			and tonumber(head_OuterCage.score) ~= 100
		then
			call:warn(ErrorSourceStrings.Keys.AQSWarn_CageMeshDistanceHead, {
				max_distance = head_OuterCage.max_distance or "unknown",
				negative_sdf_percent = string.format("%.2f", (tonumber(head_OuterCage.negative_sdf_percent) or 0) * 100),
			})
		end
	end
end

return MeasureCageDistanceHead