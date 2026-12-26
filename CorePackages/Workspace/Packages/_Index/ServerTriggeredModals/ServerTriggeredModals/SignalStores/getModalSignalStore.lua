local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local Signals = require(parent.Signals)

local createModalSignalStore = require(script.Parent.createModalSignalStore)

return Signals.createComputed(createModalSignalStore)