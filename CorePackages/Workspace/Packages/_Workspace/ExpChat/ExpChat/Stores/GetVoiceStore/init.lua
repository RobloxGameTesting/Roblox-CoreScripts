local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createVoiceStore = require(script.createVoiceStore)

return Signals.createComputed(createVoiceStore)