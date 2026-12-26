local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local AvatarSize = Foundation.Enums.AvatarSize

local function RecipientRowView(props)
	local userId = tonumber(props.userId)

	return React.createElement(Foundation.View, {
		tag = "size-full-0 auto-y padding-y-xsmall",
		LayoutOrder = props.LayoutOrder,
	}, {
		HoverSurface = React.createElement(Foundation.View, {
			onActivated = if props.isAvailable then props.onActivated else nil,
			tag = "size-full-0 auto-y padding-x-small radius-medium",
		}, {
			Row = React.createElement(Foundation.View, {
				tag = "row align-y-center gap-large size-full-0 auto-y padding-y-small",
				testId = `recipient-row-{props.userId}`,
			}, {
				Avatar = if userId
					then React.createElement(Foundation.Avatar, {
						userId = userId,
						backgroundStyle = props.avatarBackgroundStyle,
						size = AvatarSize.Large,
						LayoutOrder = 1,
					})
					else nil,

				Names = React.createElement(
					Foundation.View,
					{ tag = "col fill auto-y padding-y-xsmall", LayoutOrder = 2 },
					{
						DisplayName = React.createElement(Foundation.Text, {
							tag = "size-full-0 auto-y text-title-large text-wrap text-align-x-left content-emphasis",
							Text = props.displayName,
							LayoutOrder = 1,
						}),
						Username = if props.username ~= ""
							then React.createElement(Foundation.Text, {
								tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left",
								Text = `@{props.username}`,
								LayoutOrder = 2,
							})
							else nil,
					}
				),

				Unavailable = if not props.isAvailable
					then React.createElement(Foundation.Text, {
						tag = "auto-xy text-body-small content-default",
						Text = props.unavailableLabel,
						testId = `recipient-row-unavailable-{props.userId}`,
						LayoutOrder = 3,
					})
					else nil,
			}),
		}),
	})
end

return React.memo(RecipientRowView)