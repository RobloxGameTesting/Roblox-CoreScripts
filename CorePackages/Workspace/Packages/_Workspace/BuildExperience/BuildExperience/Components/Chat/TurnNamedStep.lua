local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local useTurnNamedStepViewModel = require(script.Parent.useTurnNamedStepViewModel)

local function TurnNamedStep(dt)
	useTurnNamedStepViewModel(dt)
	return nil
end

return TurnNamedStep