local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local HttpClient = require(parent.HttpClient)
local ProfileInsights = require(parent.ProfileInsights)

return {}