local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local AnalyticsPageEvents = require(BuildExperience.Analytics.AnalyticsPageEvents)

return React.createContext(nil)