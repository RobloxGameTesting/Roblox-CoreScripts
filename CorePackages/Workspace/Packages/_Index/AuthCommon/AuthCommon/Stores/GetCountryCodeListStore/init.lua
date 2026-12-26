local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Signals = require(parent.Signals)
local createCountryCodeListStore = require(script.createCountryCodeListStore)

return Signals.createComputed(createCountryCodeListStore)