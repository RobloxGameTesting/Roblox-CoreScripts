local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local BuildModeLaunch = require(parent.BuildExperiencePlaytestLaunch.BuildModeLaunch)
local GetPlayButtonStore = require(BuildExperience.Stores.GetPlayButtonStore)
local getCurrentExperienceProject = require(BuildExperience.utils.getCurrentExperienceProject)
local sendBuildExperienceEvent = require(script.Parent.sendBuildExperienceEvent)
local teamCreateUtils = require(parent.BuildExperiencePlaytestLaunch.teamCreateUtils)

local function getInExperienceEventIds()
	local currentExperienceProject = getCurrentExperienceProject()
	local resumeTarget = GetPlayButtonStore().getResumeTarget(false)
	local sessionId = if resumeTarget ~= nil then resumeTarget.sessionId else nil
	if resumeTarget == nil and currentExperienceProject.placeId ~= nil and teamCreateUtils.isViewer() then
		sessionId = BuildModeLaunch:getChatSessionId(currentExperienceProject.placeId)
	end
	return {
		universeId = currentExperienceProject.universeId,
		placeId = currentExperienceProject.placeId,
		conversationId = sessionId,
	}
end

return getInExperienceEventIds