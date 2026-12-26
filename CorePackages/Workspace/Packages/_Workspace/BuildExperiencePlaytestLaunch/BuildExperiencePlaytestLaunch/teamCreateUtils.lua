local BuildExperiencePlaytestLaunch = script:FindFirstAncestor("BuildExperiencePlaytestLaunch")
local FFlagBuildExperienceLibrary = require(BuildExperiencePlaytestLaunch.Parent.SharedFlags).FFlagBuildExperienceLibrary

local function isViewer(p)
	local v = p or game
	return FFlagBuildExperienceLibrary
		and v:GetEngineFeature("IsTeamCreateViewerEnabled")
		and v:GetService("RunService"):IsTeamCreateViewer()
end

return { isViewer = isViewer }