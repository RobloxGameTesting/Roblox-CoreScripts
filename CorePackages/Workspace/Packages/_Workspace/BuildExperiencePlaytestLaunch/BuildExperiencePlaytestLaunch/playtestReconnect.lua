local BuildModeLaunch = require(script.Parent.BuildModeLaunch)
local PlaytestRejoin = require(script.Parent.PlaytestRejoin)
local leaveExperience = require(script.Parent.leaveExperience)
local teamCreateUtils = require(script.Parent.teamCreateUtils)

local function isTeamTest(object) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return object:GetService("RunService"):IsTeamTest()
	end)
	return success and result == true
end

local function getRelaunchPlaceId(p)
	local object = p or game
	if not BuildModeLaunch:hasBuildMode() or teamCreateUtils.isViewer(object) then
		return nil
	end
	if object.PlaceId ~= 0 and isTeamTest(object) then -- inferred equivalent call
		return object.PlaceId
	end

	return BuildModeLaunch:getTeamTestPlaceId()
end

local function relaunch(p: number)
	PlaytestRejoin.request(p, "BuildPlaytestReconnect", true)
	leaveExperience()
end

return {
	getRelaunchPlaceId = getRelaunchPlaceId,
	relaunch = relaunch,
}