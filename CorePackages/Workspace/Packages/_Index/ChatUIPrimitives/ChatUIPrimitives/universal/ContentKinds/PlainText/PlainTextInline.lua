local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local createNextOrder = require(parent.ReactUtils).createNextOrder

local escapeRichText = require(ChatUIPrimitives.Utils.escapeRichText)
local formatInlineIcon = require(ChatUIPrimitives.Utils.formatInlineIcon)
local FFlagExpChatMessageListInlineMetrics = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListInlineMetrics)
local FFlagExpChatMessageListTranslationAndRephrase = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListTranslationAndRephrase)
local PlainTextTypes = require(script.Parent.PlainTextTypes)
local PlainTextRephraseToggle = require(script.Parent.PlainTextRephraseToggle)
local usePlainTextTranslation = require(script.Parent.usePlainTextTranslation)

local ControlState = Foundation.Enums.ControlState
local LanguageCharacters = Foundation.Enums.IconName.LanguageCharacters

local function PlainTextInline(props)
	if not FFlagExpChatMessageListTranslationAndRephrase then
		if FFlagExpChatMessageListInlineMetrics then
			local getContent = props.getContent
			local getLeadingText = props.getLeadingText
			local result = React.useMemo(function()
				return function(p)
					local text = getContent(p).displayText.text
					if getLeadingText == nil then
						return text
					end
					return getLeadingText(p) .. escapeRichText(text)
				end
			end, { getContent, getLeadingText })
			local text = SignalsReact.useSignalBinding(result)

			return React.createElement(Foundation.Text, {
				tag = "size-full-0 auto-y text-wrap text-align-x-left text-align-y-top",
				Text = text,
				RichText = getLeadingText ~= nil,
				LayoutOrder = props.LayoutOrder,
			})
		end
		local signalBinding = SignalsReact.useSignalBinding(props.getContent)
		return React.createElement(Foundation.Text, {
			tag = "size-full-0 auto-y text-wrap text-align-x-left text-align-y-top",
			Text = signalBinding:map(function(value)
				return value.displayText.text
			end),
			LayoutOrder = props.LayoutOrder,
		})
	end

	local getLeadingText = props.getLeadingText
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

	local richText = getLeadingText ~= nil or plainTextTranslation.isOffered

	local result = React.useMemo(function()
		return function(p)
			local text = plainTextTranslation.getText(p)
			if not richText then
				return text
			end
			local leadingText = if getLeadingText ~= nil then getLeadingText(p) else ""
			local text2 = if plainTextTranslation.isOffered then `{formattedInlineIcon} ` else ""
			return leadingText .. text2 .. escapeRichText(text)
		end
	end, { plainTextTranslation.getText, plainTextTranslation.isOffered, richText, getLeadingText, formattedInlineIcon })
	local text = SignalsReact.useSignalBinding(result)

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return props.getContent(p).wasRewritten == true
		end)
	end, { props.getContent })
	local signalState = SignalsReact.useSignalState(computed)

	if not plainTextTranslation.isOffered and not signalState then
		return React.createElement(Foundation.Text, {
			tag = "size-full-0 auto-y text-wrap text-align-x-left text-align-y-top",
			Text = text,
			RichText = richText,
			LayoutOrder = props.LayoutOrder,
		})
	end

	local nextOrder = createNextOrder()
	local layoutOrder = nextOrder()

	local text2 = React.createElement(Foundation.Text, {
		tag = "size-full-0 auto-y text-wrap text-align-x-left text-align-y-top",
		Text = text,
		RichText = richText,
		LayoutOrder = if plainTextTranslation.isOffered then nil else layoutOrder,
	})

	local body
	if plainTextTranslation.isOffered then
		body = React.createElement(Foundation.View, {
			tag = "size-full-0 auto-y",
			onActivated = plainTextTranslation.onToggle,
			onStateChanged = onStateChanged,
			testId = "translate-toggle",
			LayoutOrder = layoutOrder,
		}, { Text = text2 })
	else
		body = text2
	end

	return React.createElement(Foundation.View, {
		tag = "col gap-xsmall size-full-0 auto-y",
		LayoutOrder = props.LayoutOrder,
	}, {
		Body = body,
		Rephrase = if signalState
			then React.createElement(PlainTextRephraseToggle, {
				getContent = props.getContent,
				getMessageId = props.getMessageId,
				LayoutOrder = nextOrder(),
			})
			else nil,
	})
end

return PlainTextInline