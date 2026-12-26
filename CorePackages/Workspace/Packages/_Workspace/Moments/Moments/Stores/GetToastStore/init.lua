local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local Signals = require(parent.Signals)
local createToastStore = require(script.createToastStore)

return Signals.createComputed(createToastStore)