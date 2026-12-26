local Package = script.Parent.Parent.Parent
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local MeasureCagePartPlacement = {}

MeasureCagePartPlacement.categories = { ValidationEnums.UploadCategory.LAYERED_CLOTHING }
MeasureCagePartPlacement.fflag = require(Package.flags.getFFlagUGCValidateAQCagePartPlacement)

local function collectViolationDetails(violationTypes)
	local violationDetails = {}
	local count = 0
	while true do
		local violationType = violationTypes[`violation_{count}_type`]
		if violationType == nil then
			break
		end
		if violationType == "part_vertex_count_mismatch" then
			table.insert(violationDetails, {
				violationType = violationType,
				partName = violationTypes[`violation_{count}_upper_part`] or "unknown",
				expectedCount = violationTypes[`violation_{count}_expected_vertex_count`] or "?",
				actualCount = violationTypes[`violation_{count}_actual_vertex_count`] or "?",
			})
		else
			table.insert(violationDetails, {
				violationType = violationType,
				upperPart = violationTypes[`violation_{count}_upper_part`] or "unknown",
				lowerPart = violationTypes[`violation_{count}_lower_part`] or "unknown",
			})
		end
		count += 1
	end
	return violationDetails
end

function MeasureCagePartPlacement.run(call, p)
	local measure_Cage_Part_Placement = p.aqsSummaryData.Measure_Cage_Part_Placement
	if measure_Cage_Part_Placement == nil then
		call:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Cage_Part_Placement" })
		return
	end
	for cageName, violationTypes in measure_Cage_Part_Placement do
		if cageName ~= "measurement_score" then
			if violationTypes == nil or violationTypes.score == nil then
				call:warn(ErrorSourceStrings.Keys.AQSWarn_MissingData, { measureName = "Measure_Cage_Part_Placement" })
				return
			end
			if tonumber(violationTypes.score) ~= 100 then
				local violationDetails = collectViolationDetails(violationTypes)
				for _, violationDetail in violationDetails do
					if violationDetail.violationType == "part_vertex_count_mismatch" then
						call:fail(ErrorSourceStrings.Keys.AQSFail_CagePartVertexCount, {
							cageName = cageName,
							partName = violationDetail.partName,
							expectedCount = violationDetail.expectedCount,
							actualCount = violationDetail.actualCount,
						})
					else
						call:fail(ErrorSourceStrings.Keys.AQSFail_CagePartPlacement, {
							cageName = cageName,
							upperPart = violationDetail.upperPart,
							lowerPart = violationDetail.lowerPart,
						})
					end
				end
			end
		end
	end
end

return MeasureCagePartPlacement