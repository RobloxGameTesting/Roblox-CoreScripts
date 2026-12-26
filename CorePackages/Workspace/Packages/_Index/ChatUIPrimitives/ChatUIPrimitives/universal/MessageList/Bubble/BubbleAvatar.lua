local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Types = require(script.Parent.Parent.Parent.Types)
local Sizing = require(script.Parent.Parent.Parent.Sizing)

local function BubbleAvatar(props)
	local signalBinding = SignalsReact.useSignalBinding(props.getIdentity)
	local tag = Sizing.useSizing().avatar.tag
	local tag2 = Foundation.Hooks.useDefaultTags(tag, "stroke-standard stroke-default radius-circle")

	if not props.visible then
		return React.createElement(Foundation.View, {
			tag = tag,
			LayoutOrder = props.LayoutOrder,
			testId = props.testId,
		})
	end

	return React.createElement(Foundation.Image, {
		tag = tag2,
		Image = signalBinding:map(function(value)
			return if value and value.avatarContent then value.avatarContent else ""
		end),
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	})
end

return BubbleAvatar