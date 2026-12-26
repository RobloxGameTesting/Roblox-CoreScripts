local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local createNextOrder = require(parent.ReactUtils).createNextOrder
local FFlagExpChatTextChannelWindowPlayerRoles = require(parent.SharedFlags).FFlagExpChatTextChannelWindowPlayerRoles

local FFlagExpChatMessageListInlineMetrics = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListInlineMetrics)

local Types = require(script.Parent.Parent.Types)
local useIdentityNameStyle = require(script.Parent.useIdentityNameStyle)
local TextBadge = require(script.Parent.TextBadge)

local v = {}
local tag = FFlagExpChatMessageListInlineMetrics and "size-500-500 stroke-standard stroke-default radius-circle"
	or "size-400-400 stroke-standard stroke-default radius-circle"

local function IdentityInline(props)
	local nextOrder = createNextOrder()
	local signalBinding = SignalsReact.useSignalBinding(props.getIdentity)
	local textStyle = useIdentityNameStyle(signalBinding)
	local v2 = v
	if FFlagExpChatTextChannelWindowPlayerRoles then
		local computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				local identity = props.getIdentity(p)
				return if identity and identity.roles then identity.roles else v
			end)
		end, { props.getIdentity })
		v2 = SignalsReact.useSignalState(computed)
	end

	local v3 = FFlagExpChatTextChannelWindowPlayerRoles and #v2 > 0

	local children
	if v3 then
		children = {}
		for layoutOrder, v4 in v2 do
			children["role" .. layoutOrder] = React.createElement(TextBadge, {
				text = v4.displayText,
				color = v4.color,
				LayoutOrder = layoutOrder,
			})
		end
	end

	return React.createElement(Foundation.View, {
		tag = "row align-x-left align-y-center gap-xsmall auto-xy",
		LayoutOrder = props.LayoutOrder,
	}, {
		avatar = if FFlagExpChatMessageListInlineMetrics and props.showAvatar == false
			then nil
			else React.createElement(Foundation.Image, {
				tag = tag,
				testId = FFlagExpChatMessageListInlineMetrics and "identity-inline-avatar" or nil,
				Image = signalBinding:map(function(value)
					return if value and value.avatarContent then value.avatarContent else ""
				end),
				LayoutOrder = nextOrder(),
			}),
		displayName = React.createElement(Foundation.Text, {
			tag = "auto-xy",

			Text = signalBinding:map(function(value)
				if not value then
					return ""
				end
				return if v3 then value.displayName else `{value.displayName}:`
			end),
			textStyle = textStyle,
			LayoutOrder = nextOrder(),
		}),
		roles = if v3
			then React.createElement(Foundation.View, {
				tag = "row align-y-center gap-xxsmall auto-xy",

				LayoutOrder = nextOrder(),
			}, {
				badges = React.createElement(
					Foundation.View,
					{ tag = "row align-y-center gap-xsmall auto-xy", LayoutOrder = 1 },
					children
				),
				colon = React.createElement(Foundation.Text, {
					tag = "auto-xy",
					Text = ":",
					textStyle = textStyle,
					LayoutOrder = 2,
				}),
			})
			else nil,
	})
end

return IdentityInline