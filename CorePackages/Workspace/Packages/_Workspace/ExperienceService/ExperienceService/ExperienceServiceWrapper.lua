local ExperienceService = game:GetService("ExperienceService")

local parent = script.Parent
local parent2 = parent.Parent
local GameProtocolTypes = require(parent.GameProtocolTypes)
local RatingClaimTelemetry = require(parent.RatingClaimTelemetry)
local FFlagGameJoinRatingContextParams = require(parent2.SharedFlags).FFlagGameJoinRatingContextParams

local ExperienceServiceWrapper = {}
function ExperienceServiceWrapper:LaunchExperience(p, p2: string?, callback)
	if FFlagGameJoinRatingContextParams then
		local report = RatingClaimTelemetry.report(p, p2)
		p = report

		if type(report.universeId) == "string" then
			local clone = table.clone(report)
			clone.universeId = tonumber(report.universeId)
			p = clone
		end
	end
	if p2 ~= nil then
		if callback ~= nil then
			ExperienceService:LaunchExperienceFromSourceWithCallback(p, p2, callback)
		else
			ExperienceService:LaunchExperienceFromSource(p, p2)
		end
	elseif callback ~= nil then
		ExperienceService:LaunchExperienceFromSourceWithCallback(p, "", callback)
	else
		ExperienceService:LaunchExperience(p)
	end
end
function ExperienceServiceWrapper:RegisterForExperienceJoin(p)
	local result = ExperienceService:RegisterForExperienceJoin(p)
	return result
end
function ExperienceServiceWrapper:RegisterForExperienceLeave(p)
	local result = ExperienceService:RegisterForExperienceLeave(p)
	return result
end

function ExperienceServiceWrapper:LeaveExperienceWithReason(p: string)
	if game:GetEngineFeature("ExperienceLeaveReasonEnabled") then
		ExperienceService:LeaveExperienceWithReason(p)
	end
end

function ExperienceServiceWrapper:ConsumePendingExperienceLeaveWithReason()
	if not game:GetEngineFeature("ExperienceLeaveReasonEnabled") then
		return nil
	end
	return ExperienceService:ConsumePendingExperienceLeaveWithReason()
end

function ExperienceServiceWrapper:GetPendingJoinAttempt()
	return ExperienceService:GetPendingJoinAttempt()
end

function ExperienceServiceWrapper:OnNewJoinAttempt()
	return ExperienceService.OnNewJoinAttempt
end
return ExperienceServiceWrapper