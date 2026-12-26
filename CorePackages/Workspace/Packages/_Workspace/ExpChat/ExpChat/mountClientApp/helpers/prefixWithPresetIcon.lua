local TextChatService = game:GetService("TextChatService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)
local Config = require(ExpChat.Config)

local getPresetIconRichText = ExpChatShared.getPresetIconRichText

local function getChatWindowTextSize() -- 1 equivalent call inferred from this helper
	local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
	return if chatWindowConfiguration then chatWindowConfiguration.TextSize else Config.ChatWindowTextSize
end

local function prefixWithPresetIcon(p: string, p2: number?): string
	return `{getPresetIconRichText(p2 or getChatWindowTextSize())} {p}` -- inferred equivalent call
end

return prefixWithPresetIcon