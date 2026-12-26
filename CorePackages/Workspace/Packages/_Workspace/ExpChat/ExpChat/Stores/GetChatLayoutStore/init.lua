local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createChatLayoutStore = require(script.createChatLayoutStore)

return Signals.createComputed(createChatLayoutStore)