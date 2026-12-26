local parent = script.Parent.Parent
local parent2 = parent.Parent
local Signals = require(parent2.Signals)
local createDisplayStore = require(script.createDisplayStore)

return Signals.createComputed(createDisplayStore)