local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createPresetChatStore = require(script.createPresetChatStore)

return Signals.createComputed(createPresetChatStore)