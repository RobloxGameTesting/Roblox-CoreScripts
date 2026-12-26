local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local Signals = require(parent.Signals)
local createMomentsShellStackStore = require(script.createMomentsShellStackStore)

return Signals.createComputed(createMomentsShellStackStore)