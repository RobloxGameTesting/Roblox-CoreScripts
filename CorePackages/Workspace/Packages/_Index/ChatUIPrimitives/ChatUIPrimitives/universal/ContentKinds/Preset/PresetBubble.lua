local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local escapeRichText = require(ChatUIPrimitives.Utils.escapeRichText)
local BubbleStyleContext = require(script.Parent.Parent.Parent.MessageList.Bubble.BubbleStyleContext)
local useBubbleTextConstraint = require(script.Parent.Parent.useBubbleTextConstraint)
local PresetTypes = require(script.Parent.PresetTypes)
local getPresetIconRichText = require(script.Parent.getPresetIconRichText)

local function PresetBubble(props)
	local bubbleFontStyle, fontStyle = BubbleStyleContext.useBubbleFontStyle()
	local signalBinding = SignalsReact.useSignalBinding(props.getContent)
	local sizeConstraint = useBubbleTextConstraint()

	local presetIconRichText = React.useMemo(function()
		return getPresetIconRichText(fontStyle.FontSize)
	end, { fontStyle.FontSize })

	return React.createElement(Foundation.Text, {
		tag = "auto-xy text-wrap text-align-x-left text-align-y-top",
		Text = signalBinding:map(function(value)
			return `{escapeRichText(value.displayText)} {presetIconRichText}`
		end),
		textStyle = bubbleFontStyle.textStyle,
		fontStyle = fontStyle,
		sizeConstraint = sizeConstraint,
		RichText = true,
		LayoutOrder = props.LayoutOrder,
	})
end

return PresetBubble