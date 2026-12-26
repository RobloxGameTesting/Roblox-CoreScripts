local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createLeaderboardStatsStore = require(script.Parent.createLeaderboardStatsStore)

return Signals.createComputed(createLeaderboardStatsStore)