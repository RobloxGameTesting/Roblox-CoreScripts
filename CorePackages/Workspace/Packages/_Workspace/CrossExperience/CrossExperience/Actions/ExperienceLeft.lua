local CrossExperience = script:FindFirstAncestor("CrossExperience")
local dependencies = require(CrossExperience.dependencies)

local Rodux = dependencies.Rodux

return Rodux.makeActionCreator(script.Name, function()
	return {}
end)