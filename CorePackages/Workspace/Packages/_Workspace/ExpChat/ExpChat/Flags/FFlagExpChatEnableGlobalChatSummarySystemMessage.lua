local defineFastFlag = game:DefineFastFlag("ExpChatEnableGlobalChatSummarySystemMessage", false)
local enableGlobalChat3pSummary = game:GetEngineFeature("EnableGlobalChat3pSummary")
local FFlagEnableInExpChatSummaryOnLua = require(script.Parent.FFlagEnableInExpChatSummaryOnLua)

return enableGlobalChat3pSummary and defineFastFlag and FFlagEnableInExpChatSummaryOnLua