local TextChannelWindow = script:FindFirstAncestor("TextChannelWindow")
local Logger = require(TextChannelWindow.Logger)

local FFlagExpChatTextChannelWindowExpressionTrayEmoji = require(TextChannelWindow.Flags.FFlagExpChatTextChannelWindowExpressionTrayEmoji)
local sendTextToChannel = require(TextChannelWindow.sendTextToChannel)

local function sendEmojiExpression(kind: string?, p, flag: boolean)
	if not FFlagExpChatTextChannelWindowExpressionTrayEmoji or not flag or kind == nil or kind == "" then
		return false
	end
	if p == nil then
		Logger:warning("Emoji not sent: no target channel")
		return false
	end
	return sendTextToChannel(p, kind)
end

return sendEmojiExpression