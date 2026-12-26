local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local FFlagExpChatDictationStateStore = require(parent.SharedFlags).FFlagExpChatDictationStateStore

return game:DefineFastFlag("ExpChatDictationStopOnRateLimit", false) and FFlagExpChatDictationStateStore