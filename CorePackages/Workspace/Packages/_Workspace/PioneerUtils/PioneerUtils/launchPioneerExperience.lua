local PioneerUtils = script:FindFirstAncestor("PioneerUtils")
local parent = PioneerUtils.Parent

local Logger = require(parent.Loggers).Logger
local ExperienceService = require(parent.ExperienceService).ExperienceService
local GameParams = require(parent.ExperienceService).GameParams
local PioneerInfo = require(script.Parent.PioneerInfo)

local function pendingJoinTargetsPlace(pioneerRootPlaceId: number): boolean -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return ExperienceService:GetPendingJoinAttempt()
	end)
	if not success or type(result) ~= "table" then
		return false
	end
	local placeId = tonumber(result.placeId)
	return placeId ~= nil and placeId == pioneerRootPlaceId
end

local function launchPioneerExperience()
	local pioneerRootPlaceId = PioneerInfo.getPioneerRootPlaceId()
	if not pioneerRootPlaceId then
		Logger:warning("launchPioneerExperience: could not resolve a valid Pioneer root place id")
		return
	elseif pendingJoinTargetsPlace(pioneerRootPlaceId) then -- inferred equivalent call
		return
	end

	ExperienceService:LaunchExperience(GameParams.fromPlaceId(pioneerRootPlaceId), "PioneerLaunch")
end

return launchPioneerExperience