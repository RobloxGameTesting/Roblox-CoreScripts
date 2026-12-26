local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local escapeRichText = require(ChatUIPrimitives.Utils.escapeRichText)
local FFlagExpChatMessageListInlineMetrics = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListInlineMetrics)
local PresetTypes = require(script.Parent.PresetTypes)
local getPresetIconRichText = require(script.Parent.getPresetIconRichText)

local function PresetInline(props)
	local tokens = Foundation.Hooks.useTokens()
	local presetIconRichText = React.useMemo(function()
		return getPresetIconRichText(tokens.Typography.BodyLarge.FontSize)
	end, { tokens })
	if FFlagExpChatMessageListInlineMetrics then
		local getContent = props.getContent
		local getLeadingText = props.getLeadingText
		local result = React.useMemo(function()
			return function(p)
				local text = `{escapeRichText(getContent(p).displayText)} {presetIconRichText}`
				if getLeadingText == nil then
					return text
				end
				return getLeadingText(p) .. text
			end
		end, { getContent, getLeadingText, presetIconRichText })
		local text = SignalsReact.useSignalBinding(result)

		return React.createElement(Foundation.Text, {
			tag = "size-full-0 auto-y text-wrap text-align-x-left text-align-y-top",
			Text = text,
			RichText = true,
			LayoutOrder = props.LayoutOrder,
		})
	end
	local signalBinding = SignalsReact.useSignalBinding(props.getContent)
	return React.createElement(Foundation.Text, {
		tag = "size-full-0 auto-y text-wrap text-align-x-left text-align-y-top",
		Text = signalBinding:map(function(value)
			return `{escapeRichText(value.displayText)} {presetIconRichText}`
		end),
		RichText = true,
		LayoutOrder = props.LayoutOrder,
	})
end

return PresetInline