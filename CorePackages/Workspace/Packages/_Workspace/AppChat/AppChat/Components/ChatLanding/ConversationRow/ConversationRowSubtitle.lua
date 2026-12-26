local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local function isNonEmpty(text)
	if typeof(text) == "string" then
		return text ~= ""
	end
	return text:map(function(value: string)
		return value ~= ""
	end)
end

local function ConversationRowSubtitle(props)
	local nonEmpty = React.useMemo(function()
		return isNonEmpty(props.subtitleText)
	end, { props.subtitleText })
	local nonEmpty2 = React.useMemo(function()
		return isNonEmpty(props.timestampText)
	end, { props.timestampText })

	return React.createElement(Foundation.View, {
		tag = "row align-y-center gap-xsmall size-full-0 auto-y padding-right-medium clip",
		LayoutOrder = props.LayoutOrder,
	}, {
		subtitle = React.createElement(Foundation.Text, {
			tag = "shrink auto-xy text-body-small text-align-x-left text-truncate-split content-default",
			Text = props.subtitleText,
			Visible = nonEmpty,
			LayoutOrder = 1,
		}),

		inlineTimestamp = React.createElement(Foundation.View, {
			tag = "row align-y-center gap-xsmall auto-xy",
			Visible = nonEmpty2,
			LayoutOrder = 2,
			testId = "conversation-row-inline-timestamp",
		}, {
			separator = React.createElement(Foundation.Text, {
				tag = "auto-xy text-body-small content-default",
				Text = "·",
				Visible = nonEmpty,
				LayoutOrder = 1,
			}),

			timestamp = React.createElement(Foundation.Text, {
				tag = "auto-xy text-body-small content-default",
				Text = props.timestampText,
				LayoutOrder = 2,
				testId = "conversation-row-timestamp",
			}),
		}),
	})
end

return React.memo(ConversationRowSubtitle)