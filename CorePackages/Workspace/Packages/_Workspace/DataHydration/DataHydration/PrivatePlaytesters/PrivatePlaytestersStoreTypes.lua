local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local HttpClient = require(parent.HttpClient)
local Signals = require(parent.Signals)

return {}