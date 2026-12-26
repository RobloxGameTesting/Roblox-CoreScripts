local Localization = script:FindFirstAncestor("Localization")
local parent = Localization.Parent

local Signals = require(parent.Signals)
local createLocalizationServiceStore = require(script.createLocalizationServiceStore)

return Signals.createComputed(createLocalizationServiceStore)