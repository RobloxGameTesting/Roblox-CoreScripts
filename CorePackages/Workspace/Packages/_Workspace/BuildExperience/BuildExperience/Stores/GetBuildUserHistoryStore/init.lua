local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)

local createBuildUserHistoryStore = require(script.createBuildUserHistoryStore)

return Signals.createComputed(function()
	return createBuildUserHistoryStore()
end)