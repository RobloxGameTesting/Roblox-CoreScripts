local parent = script.Parent.Parent
local parent2 = parent.Parent
local Signals = require(parent2.Signals)
local createInputModeStore = require(script.createInputModeStore)

return Signals.createComputed(createInputModeStore)