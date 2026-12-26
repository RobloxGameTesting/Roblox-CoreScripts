local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local UIBlox = require(parent.UIBlox)

local summaryMessageRichText = require(ExpChat.summaryMessageRichText)

local defineFastFlag = game:DefineFastFlag("ExpChatAlignSystemMessageStyling", false)

local function generateRichSystemMessageTextFormat(text: string, flag: boolean?, callback)
	if defineFastFlag and not flag and callback == nil then
		return summaryMessageRichText.wrapInSummaryMutedStyle(text)
	end
	local text2 = string.format(
		'<font color="#%s">%s</font>',
		if flag then UIBlox.App.Style.Colors.Red:ToHex() else UIBlox.App.Style.Colors.LightGrey:ToHex(),
		text
	)

	if callback then
		text2 = callback(text2)
	end

	return text2
end

return generateRichSystemMessageTextFormat