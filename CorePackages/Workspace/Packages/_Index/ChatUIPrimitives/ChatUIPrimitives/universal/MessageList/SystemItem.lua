local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local escapeRichText = require(ChatUIPrimitives.Utils.escapeRichText)
local formatInlineIcon = require(ChatUIPrimitives.Utils.formatInlineIcon)
local SystemContentModel = require(script.Parent.Parent.ContentKinds.System.SystemContentModel)
local Sizing = require(script.Parent.Parent.Sizing)
local groupMessages = require(script.Parent.groupMessages)

local function systemRichText(itemSignal)
	local content = itemSignal.message.contents[1]
	local detail = if content ~= nil then SystemContentModel.getDetail(content) else nil
	if detail == nil then
		return ""
	end

	local text = if detail.richText == true then detail.text else escapeRichText(detail.text)
	if detail.iconName ~= nil then
		return `{formatInlineIcon(detail.iconName, { weight = "600" })} {text}`
	end
	return text
end

local function SystemItem(props)
	local text = SignalsReact.useSignalBinding(function(p)
		return systemRichText(props.itemSignal(p))
	end)
	local sizing = Sizing.useSizing()
	local tag = Foundation.Hooks.useDefaultTags(
		sizing.system.tag,
		"size-full-0 auto-y text-wrap text-align-x-center content-muted"
	)

	return React.createElement(Foundation.Text, {
		tag = tag,
		Text = text,
		RichText = true,
		testId = "message-system",
	})
end

return SystemItem