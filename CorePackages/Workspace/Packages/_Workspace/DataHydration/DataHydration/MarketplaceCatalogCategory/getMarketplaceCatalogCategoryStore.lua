local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createMarketplaceCatalogCategoryStore = require(script.Parent.createMarketplaceCatalogCategoryStore)

return Signals.createComputed(createMarketplaceCatalogCategoryStore)