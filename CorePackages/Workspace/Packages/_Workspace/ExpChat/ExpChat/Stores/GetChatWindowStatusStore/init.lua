local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createChatWindowStatusStore = require(script.createChatWindowStatusStore)

return Signals.createComputed(createChatWindowStatusStore)