local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Types = require(script.Parent.Parent.Parent.Types)
local Sizing = require(script.Parent.Parent.Parent.Sizing)
local useIdentityNameStyle = require(script.Parent.Parent.Parent.Identity.useIdentityNameStyle)

local flexItem = { ItemLineAlignment = Enum.ItemLineAlignment.Start }

local function BubbleUsername(props)
	local signalBinding = SignalsReact.useSignalBinding(props.getIdentity)
	local textStyle = useIdentityNameStyle(signalBinding)
	local sizing = Sizing.useSizing()
	local tag = Foundation.Hooks.useDefaultTags(sizing.username.tag, "auto-xy text-align-x-left")

	return React.createElement(Foundation.Text, {
		tag = tag,
		flexItem = flexItem,
		Text = signalBinding:map(function(value)
			return if value then value.displayName else ""
		end),
		textStyle = textStyle,
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	})
end

return BubbleUsername