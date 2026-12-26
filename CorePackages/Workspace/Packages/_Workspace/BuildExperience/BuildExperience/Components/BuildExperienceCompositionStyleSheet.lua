local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local AppComposition = require(parent.AppComposition)
local React = require(parent.React)

local CompositionStyleSheet = AppComposition.CompositionStyleSheet

local function BuildExperienceCompositionStyleSheet()
	return if CompositionStyleSheet then React.createElement(CompositionStyleSheet) else nil
end

return BuildExperienceCompositionStyleSheet