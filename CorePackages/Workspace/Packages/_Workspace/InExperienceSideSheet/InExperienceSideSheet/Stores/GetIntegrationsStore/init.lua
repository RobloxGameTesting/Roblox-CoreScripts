local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local parent = InExperienceSideSheet.Parent
local Signals = require(parent.Signals)
local createIntegrationsStore = require(script.createIntegrationsStore)

return Signals.createComputed(createIntegrationsStore)