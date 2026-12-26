local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Signals = require(parent.Signals)
local createPasswordManagerUsageStore = require(script.createPasswordManagerUsageStore)

return Signals.createComputed(createPasswordManagerUsageStore)