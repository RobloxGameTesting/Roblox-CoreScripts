local CrossExperience = script:FindFirstAncestor("CrossExperience")
local dependencies = require(CrossExperience.dependencies)
local Types = require(CrossExperience.Types)

local Rodux = dependencies.Rodux

return Rodux.makeActionCreator(script.Name, function(participant)
	return {
		payload = { participant = participant },
	}
end)