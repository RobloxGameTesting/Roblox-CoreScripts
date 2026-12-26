local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local Signals = require(parent.Signals)

local createCatalogPageRequestIdStore = require(script.createCatalogPageRequestIdStore)

return Signals.createComputed(createCatalogPageRequestIdStore)