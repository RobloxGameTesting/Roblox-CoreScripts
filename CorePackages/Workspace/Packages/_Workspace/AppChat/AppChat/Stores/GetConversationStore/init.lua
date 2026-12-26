local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)

local createConversationStore = require(script.createConversationStore)

return Signals.createComputed(createConversationStore)