local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local useTurnStepCounterViewModel = require(script.Parent.useTurnStepCounterViewModel)

local function TurnStepCounter(p)
	useTurnStepCounterViewModel(p)
	return nil
end

return TurnStepCounter