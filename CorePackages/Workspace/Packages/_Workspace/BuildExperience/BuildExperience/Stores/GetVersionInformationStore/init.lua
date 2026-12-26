local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)

local createVersionInformationStore = require(script.createVersionInformationStore)

return Signals.createComputed(createVersionInformationStore)