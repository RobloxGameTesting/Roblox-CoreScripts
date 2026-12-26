local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local Signals = require(parent.Signals)

local createAvatarsTabSearchInfoStore = require(script.createAvatarsTabSearchInfoStore)

return Signals.createComputed(createAvatarsTabSearchInfoStore)