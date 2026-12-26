local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local createPlayButtonStore = require(script.createPlayButtonStore)

return Signals.createComputed(createPlayButtonStore)