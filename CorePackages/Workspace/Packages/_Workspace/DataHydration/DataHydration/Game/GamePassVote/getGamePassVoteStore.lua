local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createGamePassVoteStore = require(script.Parent.createGamePassVoteStore)

return Signals.createComputed(function()
	return createGamePassVoteStore()
end)