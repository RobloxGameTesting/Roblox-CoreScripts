local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local createNextOrder = require(parent.ReactUtils).createNextOrder

local escapeRichText = require(ChatUIPrimitives.Utils.escapeRichText)
local formatInlineIcon = require(ChatUIPrimitives.Utils.formatInlineIcon)
local FFlagExpChatMessageListTranslationAndRephrase = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListTranslationAndRephrase)
local BubbleStyleContext = require(script.Parent.Parent.Parent.MessageList.Bubble.BubbleStyleContext)
local useBubbleTextConstraint = require(script.Parent.Parent.useBubbleTextConstraint)
local PlainTextTypes = require(script.Parent.PlainTextTypes)
local PlainTextRephraseToggle = require(script.Parent.PlainTextRephraseToggle)
local usePlainTextTranslation = require(script.Parent.usePlainTextTranslation)

local ControlState = Foundation.Enums.ControlState
local LanguageCharacters = Foundation.Enums.IconName.LanguageCharacters

local function PlainTextBubble(props)
	local bubbleFontStyle, fontStyle = BubbleStyleContext.useBubbleFontStyle()
	local sizeConstraint = useBubbleTextConstraint()

	if not FFlagExpChatMessageListTranslationAndRephrase then
		local signalBinding = SignalsReact.useSignalBinding(props.getContent)
		return React.createElement(Foundation.Text, {
			tag = "auto-xy text-wrap text-align-x-left text-align-y-top",
			Text = signalBinding:map(function(value)
				return value.displayText.text
			end),
			textStyle = bubbleFontStyle.textStyle,
			fontStyle = fontStyle,
			sizeConstraint = sizeConstraint,
			LayoutOrder = props.LayoutOrder,
		})
	end

	local plainTextTranslation = usePlainTextTranslation(props.getContent, props.getMessageId)
	local state, setState = React.useState(false)

	local onStateChanged = React.useCallback(function(p)
		setState(p == ControlState.Hover or p == ControlState.Pressed)
	end, {})

	local formattedInlineIcon = React.useMemo(function()
		return formatInlineIcon(LanguageCharacters, {
			weight = state and "700" or "400",
		})
	end, { state })

	local result = React.useMemo(function()
		return function(p)
			local text = plainTextTranslation.getText(p)
			if not plainTextTranslation.isOffered then
				return text
			end
			return `{formattedInlineIcon} {escapeRichText(text)}`
		end
	end, { plainTextTranslation.getText, plainTextTranslation.isOffered, formattedInlineIcon })
	local text = SignalsReact.useSignalBinding(result)

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return props.getContent(p).wasRewritten == true
		end)
	end, { props.getContent })
	local signalState = SignalsReact.useSignalState(computed)

	if not plainTextTranslation.isOffered and not signalState then
		return React.createElement(Foundation.Text, {
			tag = "auto-xy text-wrap text-align-x-left text-align-y-top",
			Text = text,
			textStyle = bubbleFontStyle.textStyle,
			fontStyle = fontStyle,
			sizeConstraint = sizeConstraint,
			LayoutOrder = props.LayoutOrder,
		})
	end

	local nextOrder = createNextOrder()
	local layoutOrder = nextOrder()
	local isOffered = plainTextTranslation.isOffered

	local text2 = React.createElement(Foundation.Text, {
		tag = "auto-xy text-wrap text-align-x-left text-align-y-top",
		Text = text,
		RichText = isOffered,
		textStyle = bubbleFontStyle.textStyle,
		fontStyle = fontStyle,
		sizeConstraint = sizeConstraint,
		LayoutOrder = if plainTextTranslation.isOffered then nil else layoutOrder,
	})

	local body
	if plainTextTranslation.isOffered then
		body = React.createElement(Foundation.View, {
			tag = "auto-xy",
			onActivated = plainTextTranslation.onToggle,
			onStateChanged = onStateChanged,
			testId = "translate-toggle",
			LayoutOrder = layoutOrder,
		}, { Text = text2 })
	else
		body = text2
	end

	return React.createElement(Foundation.View, {
		tag = "col gap-xsmall auto-xy",
		LayoutOrder = props.LayoutOrder,
	}, {
		Body = body,
		Rephrase = if signalState
			then React.createElement(PlainTextRephraseToggle, {
				getContent = props.getContent,
				getMessageId = props.getMessageId,
				sizeConstraint = sizeConstraint,
				LayoutOrder = nextOrder(),
			})
			else nil,
	})
end

return PlainTextBubble