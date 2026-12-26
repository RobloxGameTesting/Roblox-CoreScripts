local parent = script:FindFirstAncestor("AppChat").Parent
local Signals = require(parent.Signals)

local createModalsStore = require(script.createModalsStore)

return Signals.createComputed(createModalsStore)