local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local Signals = require(parent.Signals)
local t = require(parent.t)

local favoriteResponseValidator = t.interface({ isFavorited = t.optional(t.boolean) })

return { favoriteResponseValidator = favoriteResponseValidator }