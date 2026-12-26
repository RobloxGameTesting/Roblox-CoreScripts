local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local escapeRichText = require(ChatUIPrimitives.Utils.escapeRichText)
local FFlagExpChatMessageListInlineMetrics = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListInlineMetrics)
local EmojiContentModel = require(script.Parent.EmojiContentModel)
local EmojiTypes = require(script.Parent.EmojiTypes)

local function EmojiInline(props)
	if FFlagExpChatMessageListInlineMetrics then
		local tokens = Foundation.Hooks.useTokens()
		local fontSize = tokens.Typography.HeadingSmall.FontSize
		local getContent = props.getContent
		local getLeadingText = props.getLeadingText
		local result = React.useMemo(function()
			return function(p)
				local displayText = EmojiContentModel.getDisplayText(getContent(p))
				if getLeadingText == nil then
					return displayText
				end
				return `{getLeadingText(p)}<font size="{fontSize}">{escapeRichText(displayText)}</font>`
			end
		end, { getContent, getLeadingText, fontSize })
		local text = SignalsReact.useSignalBinding(result)
		local richText = getLeadingText ~= nil

		return React.createElement(Foundation.Text, {
			tag = {
				["size-full-0 auto-y text-wrap text-align-x-left text-align-y-top"] = true,
				["text-heading-small"] = not richText,
			},
			Text = text,
			RichText = richText,
			LayoutOrder = props.LayoutOrder,
		})
	end
	local signalBinding = SignalsReact.useSignalBinding(props.getContent)

	return React.createElement(Foundation.Text, {
		tag = "size-full-0 auto-y text-heading-small text-wrap text-align-x-left text-align-y-top",
		Text = signalBinding:map(EmojiContentModel.getDisplayText),
		LayoutOrder = props.LayoutOrder,
	})
end

return EmojiInline