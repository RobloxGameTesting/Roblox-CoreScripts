local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

return React.createContext(nil)