local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local FFlagExpChatContinuousListeningChatIconDot = require(parent.SharedFlags).FFlagExpChatContinuousListeningChatIconDot

return game:DefineFastFlag("ExpChatContinuousDictationIdleFade", false) and FFlagExpChatContinuousListeningChatIconDot