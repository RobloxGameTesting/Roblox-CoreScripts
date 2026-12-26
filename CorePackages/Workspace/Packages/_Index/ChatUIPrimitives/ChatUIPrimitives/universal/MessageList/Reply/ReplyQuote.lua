local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local escapeRichText = require(ChatUIPrimitives.Utils.escapeRichText)
local formatInlineIcon = require(ChatUIPrimitives.Utils.formatInlineIcon)
local BubbleView = require(script.Parent.Parent.Bubble.BubbleView)
local Sizing = require(script.Parent.Parent.Parent.Sizing)

local function BubbleReplyQuote(props)
	local sizing = Sizing.useSizing()
	local tokens = Foundation.Hooks.useTokens()
	local isObservingUser = props.isObservingUser
	local reply = sizing.reply
	local cornerRadius = sizing.bubble.cornerRadius
	local contentMaxWidth = sizing.bubble.contentMaxWidth
	local tag = Foundation.Hooks.useDefaultTags(
		if isObservingUser then reply.rightLabelTag else reply.leftLabelTag,
		"auto-xy content-muted"
	)

	local cornerRadii = React.useMemo(function()
		return {
			topLeft = cornerRadius,
			topRight = cornerRadius,
			bottomLeft = cornerRadius,
			bottomRight = cornerRadius,
		}
	end, { cornerRadius })
	local sizeConstraint = React.useMemo(function()
		return {
			MinSize = Vector2.new(0, 0),
			MaxSize = Vector2.new(contentMaxWidth, math.huge),
		}
	end, { contentMaxWidth })
	local sizeConstraint2 = React.useMemo(function()
		return {
			MinSize = Vector2.new(0, 0),
			MaxSize = Vector2.new(reply.textMaxWidth, reply.textMaxHeight),
		}
	end, { reply.textMaxWidth, reply.textMaxHeight })

	return React.createElement(Foundation.View, {
		tag = {
			["col gap-xxsmall auto-xy padding-bottom-xxsmall"] = true,
			["align-x-right"] = isObservingUser,
			["align-x-left"] = not isObservingUser,
		},
		LayoutOrder = props.LayoutOrder,
	}, {
		Label = if props.label ~= nil
			then React.createElement(Foundation.Text, {
				tag = tag,
				Text = props.label,
				TextTruncate = Enum.TextTruncate.AtEnd,
				sizeConstraint = sizeConstraint,
				LayoutOrder = 1,
				testId = "message-reply-label",
			})
			else nil,

		Quote = React.createElement(
			Foundation.View,
			{ tag = "row gap-small auto-xy", LayoutOrder = 2, testId = "message-reply-quote" },
			{
				Marker = React.createElement(Foundation.View, {
					tag = "self-stretch radius-circle bg-shift-400",
					Size = UDim2.fromOffset(reply.markerWidth, 0),
					LayoutOrder = if isObservingUser then 2 else 1,
					testId = "message-reply-marker",
				}),
				Bubble = React.createElement(BubbleView, {
					backgroundStyle = tokens.Color.Shift.Shift_200,
					cornerRadii = cornerRadii,
					LayoutOrder = if isObservingUser then 1 else 2,
				}, {
					Text = React.createElement(Foundation.Text, {
						tag = "auto-xy text-wrap text-align-x-left text-align-y-top content-muted",
						fontStyle = reply.fontStyle,
						Text = props.text,
						TextTruncate = Enum.TextTruncate.AtEnd,
						sizeConstraint = sizeConstraint2,
						testId = "message-reply",
					}),
				}),
			}
		),
	})
end

local function InlineReplyQuote(props)
	local text = React.useMemo(function(): string
		local text = string.gsub(props.text, "%s+", " ")
		return `{formatInlineIcon(Foundation.Enums.IconName.ArrowCurlToLeft, { weight = "600" })} {escapeRichText(
			text
		)}`
	end, { props.text })

	return React.createElement(Foundation.Text, {
		tag = "size-full-0 auto-y text-caption-small text-align-x-left content-muted",
		Text = text,
		RichText = true,
		TextTruncate = Enum.TextTruncate.AtEnd,
		LayoutOrder = props.LayoutOrder,
		testId = "message-reply",
	})
end

return {
	Bubble = BubbleReplyQuote,
	Inline = InlineReplyQuote,
}