local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFFlagUGCValidateAQScoreWarnings = require(Package.flags.getFFlagUGCValidateAQScoreWarnings)

local defineFastInt = game:DefineFastInt("UGCMinCageRelevancyThreshold", 10)

local MeasureCageRelevancy = {}

MeasureCageRelevancy.categories = {
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
}

function MeasureCageRelevancy.run(call, p)
	local handle_OuterCage = p.aqsSummaryData.Measure_Cage_Relevancy.Handle_OuterCage
	local outer_cage_face_relevant_percent = handle_OuterCage
		and tonumber(handle_OuterCage.outer_cage_face_relevant_percent)
	if outer_cage_face_relevant_percent == nil then
		error("Measure_Cage_Relevancy: AQS summary missing required fields")
	else
		if outer_cage_face_relevant_percent * 100 < defineFastInt then
			call:fail(ErrorSourceStrings.Keys.MeasureCageRelevancy, {
				outer_cage_face_irrelevant_percent = string.format("%.2f", 100 - outer_cage_face_relevant_percent * 100),
			})
		end
		if
			getFFlagUGCValidateAQScoreWarnings()
			and handle_OuterCage.score ~= nil
			and tonumber(handle_OuterCage.score) ~= 100
		then
			call:warn(ErrorSourceStrings.Keys.AQSWarn_CageRelevancy, {
				irrelevant_percent = string.format(
					"%.2f",
					100 - (tonumber(handle_OuterCage.outer_cage_face_relevant_percent) or 0) * 100
				),
			})
		end
	end
end

return MeasureCageRelevancy