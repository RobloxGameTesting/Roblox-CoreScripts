local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Countdown = require(script.Parent.Countdown)

local function ModerationTimeout(props)
	local tokens = Foundation.Hooks.useTokens()
	local untilTimestamp = props.state.untilTimestamp

	if props.state.status == "loading" then
		return React.createElement(Foundation.View, {
			tag = "row align-x-center align-y-center size-full",
			GroupTransparency = props.transparency,
			testId = "moderationTimeoutLoading",
		}, {
			Spinner = React.createElement(Foundation.Loading, {
				size = Foundation.Enums.IconSize.Medium,
			}),
		})
	end

	return React.createElement(Foundation.View, {
		tag = "row align-y-center gap-small size-full padding-left-large padding-right-medium",
		GroupTransparency = props.transparency,
		testId = "moderationTimeout",
	}, {
		Copy = React.createElement(Foundation.Text, {
			tag = "fill auto-y text-body-medium text-no-wrap text-align-x-left text-truncate-end content-system-alert",
			Text = props.state.text or "",
			LayoutOrder = 1,
		}),
		Trailing = React.createElement(
			Foundation.View,
			{ tag = "row align-y-center gap-small auto-xy", LayoutOrder = 2 },
			{
				Countdown = if untilTimestamp ~= nil
					then React.createElement(Countdown, {
						untilTimestamp = untilTimestamp,
						LayoutOrder = 1,
					})
					else nil,

				AlertIcon = React.createElement(Foundation.Icon, {
					name = Foundation.Enums.IconName.TriangleExclamation,
					size = Foundation.Enums.IconSize.Medium,
					style = tokens.Color.System.Alert,
					LayoutOrder = 2,
				}),
			}
		),
	})
end

return ModerationTimeout