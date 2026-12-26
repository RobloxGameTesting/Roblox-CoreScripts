local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createGameDeveloperProductStore = require(script.Parent.createGameDeveloperProductStore)

return Signals.createComputed(createGameDeveloperProductStore)