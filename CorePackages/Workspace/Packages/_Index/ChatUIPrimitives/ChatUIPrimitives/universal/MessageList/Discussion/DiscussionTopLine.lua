local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Types = require(script.Parent.Parent.Parent.Types)
local MessageTimestamp = require(script.Parent.Parent.Parent.Adornments.MessageTimestamp)
local useIdentityNameStyle = require(script.Parent.Parent.Parent.Identity.useIdentityNameStyle)

local function toDisplayName(p)
	return if p then p.displayName else ""
end

local function DiscussionTopLine(props)
	local signalBinding = SignalsReact.useSignalBinding(props.getIdentity)
	local text = React.useMemo(function()
		return signalBinding:map(toDisplayName)
	end, { signalBinding })
	local textStyle = useIdentityNameStyle(signalBinding)

	return React.createElement(Foundation.View, {
		tag = props.tag,
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	}, {
		Name = React.createElement(Foundation.Text, {
			tag = props.nameTag,
			Text = text,
			textStyle = textStyle,
			LayoutOrder = 1,
			testId = "discussion-name",
		}),
		Timestamp = React.createElement(MessageTimestamp, {
			getSentAtUnixMilliseconds = props.getSentAtUnixMilliseconds,
			tag = props.timestampTag,
			LayoutOrder = 2,
			testId = "discussion-timestamp",
		}),
	})
end

return React.memo(DiscussionTopLine)