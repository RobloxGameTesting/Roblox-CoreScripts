local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createTransparencyStore = require(script.createTransparencyStore)

return Signals.createComputed(createTransparencyStore)