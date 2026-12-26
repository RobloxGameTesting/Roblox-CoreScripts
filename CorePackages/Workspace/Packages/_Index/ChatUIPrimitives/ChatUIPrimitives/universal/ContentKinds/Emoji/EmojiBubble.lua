local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local BubbleStyleContext = require(script.Parent.Parent.Parent.MessageList.Bubble.BubbleStyleContext)
local useBubbleTextConstraint = require(script.Parent.Parent.useBubbleTextConstraint)
local EmojiContentModel = require(script.Parent.EmojiContentModel)
local EmojiTypes = require(script.Parent.EmojiTypes)

local function EmojiBubble(props)
	local tokens = Foundation.Hooks.useTokens()
	local bubbleStyle = BubbleStyleContext.useBubbleStyle()
	local signalBinding = SignalsReact.useSignalBinding(props.getContent)

	local fontStyle = React.useMemo(function()
		local headingSmall = tokens.Typography.HeadingSmall
		return {
			Font = headingSmall.Font,
			FontSize = headingSmall.FontSize,
			LineHeight = headingSmall.LineHeight,
		}
	end, { tokens })
	local sizeConstraint = useBubbleTextConstraint()

	return React.createElement(Foundation.Text, {
		tag = "auto-xy text-wrap text-align-x-left text-align-y-top",
		Text = signalBinding:map(EmojiContentModel.getDisplayText),
		textStyle = bubbleStyle.textStyle,
		fontStyle = fontStyle,
		sizeConstraint = sizeConstraint,
		LayoutOrder = props.LayoutOrder,
	})
end

return EmojiBubble