local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local createSocialLinkInfoStore = require(script.Parent.createSocialLinkInfoStore)

return Signals.createComputed(createSocialLinkInfoStore)