local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local FFlagEnableClientSummarySystemMessageOnLua = require(parent.SharedFlags).FFlagEnableClientSummarySystemMessageOnLua

local enableInExpChatSummary2 = game:GetEngineFeature("EnableInExpChatSummary2")
local defineFastFlag = game:DefineFastFlag("EnableInExpChatSummaryOnLua4", false)

return enableInExpChatSummary2 and (defineFastFlag or FFlagEnableClientSummarySystemMessageOnLua)