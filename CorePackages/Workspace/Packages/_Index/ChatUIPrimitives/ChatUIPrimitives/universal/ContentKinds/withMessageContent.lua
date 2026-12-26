local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Signals = require(parent.Signals)

local FFlagExpChatMessageListInlineMetrics = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListInlineMetrics)
local FFlagExpChatMessageListTranslationAndRephrase = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListTranslationAndRephrase)
local Types = require(script.Parent.Parent.Types)

local function withMessageContent(p, callback)
	local function MessageContentAdapter(props)
		local getContent = React.useMemo(function()
			return function(p)
				local result = callback(props.getContent(p))
				assert(result ~= nil, "Message content did not match its registered renderer")
				return result
			end
		end, { props.getContent })

		return React.createElement(p, {
			getContent = getContent,
			getMessageId = if FFlagExpChatMessageListTranslationAndRephrase then props.getMessageId else nil,
			LayoutOrder = props.LayoutOrder,
			getLeadingText = if FFlagExpChatMessageListInlineMetrics then props.getLeadingText else nil,
		})
	end

	return MessageContentAdapter
end

return withMessageContent