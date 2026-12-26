local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createDictationStateStore = require(script.createDictationStateStore)

return Signals.createComputed(createDictationStateStore)