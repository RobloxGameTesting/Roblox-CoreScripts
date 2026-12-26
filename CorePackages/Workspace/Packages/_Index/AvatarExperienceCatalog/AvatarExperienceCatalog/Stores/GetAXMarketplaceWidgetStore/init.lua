local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local Signals = require(parent.Signals)

local createAXMarketplaceWidgetStore = require(script.createAXMarketplaceWidgetStore)

return Signals.createComputed(createAXMarketplaceWidgetStore)