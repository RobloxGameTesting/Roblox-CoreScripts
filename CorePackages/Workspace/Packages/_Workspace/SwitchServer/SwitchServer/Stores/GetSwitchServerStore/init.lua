local SwitchServer = script:FindFirstAncestor("SwitchServer")
local parent = SwitchServer.Parent

local Signals = require(parent.Signals)
local createSwitchServerStore = require(script.createSwitchServerStore)

return Signals.createComputed(createSwitchServerStore)