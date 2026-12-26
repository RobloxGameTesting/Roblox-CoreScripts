local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local formatSystemRichText = require(script.Parent.formatSystemRichText)
local SystemTypes = require(script.Parent.SystemTypes)

local function SystemInline(props)
	local text = SignalsReact.useSignalBinding(function(p)
		return formatSystemRichText(props.getContent(p))
	end)

	return React.createElement(Foundation.Text, {
		tag = "size-full-0 auto-y text-wrap text-align-x-left text-align-y-top",
		Text = text,
		RichText = true,
		testId = "message-system",
	})
end

return SystemInline