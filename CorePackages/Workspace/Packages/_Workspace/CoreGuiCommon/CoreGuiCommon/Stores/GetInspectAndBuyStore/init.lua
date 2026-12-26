local CoreGuiCommon = script:FindFirstAncestor("CoreGuiCommon")
local parent = CoreGuiCommon.Parent
local Signals = require(parent.Signals)
local createInspectAndBuyStore = require(script.createInspectAndBuyStore)

return Signals.createComputed(createInspectAndBuyStore)