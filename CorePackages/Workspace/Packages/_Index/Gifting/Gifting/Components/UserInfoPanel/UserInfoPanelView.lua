local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Avatar = Foundation.Avatar
local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View
local AvatarSize = Foundation.Enums.AvatarSize
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local IconVariant = Foundation.Enums.IconVariant
local useTokens = Foundation.Hooks.useTokens

local function renderDetail(text: string, name: string, style, testId: string, layoutOrder: number)
	return React.createElement(View, {
		tag = "row align-y-center gap-xsmall auto-xy",
		testId = testId,
		LayoutOrder = layoutOrder,
	}, {
		Icon = React.createElement(Icon, {
			name = name,
			variant = IconVariant.Filled,
			size = IconSize.XSmall,
			style = style,
			testId = `{testId}-icon`,
			LayoutOrder = 1,
		}),
		Label = React.createElement(Text, {
			tag = "auto-xy text-body-medium content-default text-no-wrap",
			Text = text,
			LayoutOrder = 2,
		}),
	})
end

local function UserInfoPanelView(props)
	local tokens = useTokens()
	local userId = tonumber(props.userId)
	local hasFriendDurationText = props.friendDurationText ~= nil
		or props.mutualFriendsText ~= nil
		or props.joinedText ~= nil

	return React.createElement(View, {
		tag = "col align-x-center gap-large size-full-0 auto-y padding-large radius-large bg-shift-100",
		testId = "UserInfoPanelView",
		LayoutOrder = props.LayoutOrder,
	}, {
		Identity = React.createElement(
			View,
			{ tag = "col align-x-center gap-small size-full-0 auto-y", LayoutOrder = 1 },
			{
				Avatar = if userId
					then React.createElement(Avatar, {
						userId = userId,
						size = AvatarSize.Large,
						backgroundStyle = tokens.Color.Shift.Shift_300,
						LayoutOrder = 1,
					})
					else nil,

				Names = React.createElement(
					View,
					{ tag = "col align-x-center size-full-0 auto-y", LayoutOrder = 2 },
					{
						DisplayName = React.createElement(Text, {
							tag = "size-full-0 auto-y text-title-medium text-align-x-center content-emphasis",
							Text = props.displayName,
							testId = "user-info-panel-display-name",
							LayoutOrder = 1,
						}),
						Username = if props.username
							then React.createElement(Text, {
								tag = "size-full-0 auto-y text-body-small text-align-x-center content-default",
								Text = `@{props.username}`,
								testId = "user-info-panel-username",
								LayoutOrder = 2,
							})
							else nil,
					}
				),
			}
		),

		Details = if hasFriendDurationText
			then React.createElement(
				View,
				{
					tag = "row wrap align-x-center align-y-center gap-medium size-full-0 auto-y",
					testId = "user-info-panel-details",
					LayoutOrder = 2,
				},
				{
					FriendDuration = if props.friendDurationText
						then renderDetail(
							props.friendDurationText,
							IconName.Calendar,
							tokens.Color.Content.Default,
							"user-info-panel-friend-duration",
							1
						)
						else nil,

					MutualFriends = if props.mutualFriendsText
						then renderDetail(
							props.mutualFriendsText,
							IconName.TwoPeople,
							tokens.Color.Content.Default,
							"user-info-panel-mutual-friends",
							2
						)
						else nil,

					Joined = if props.joinedText
						then renderDetail(
							props.joinedText,
							IconName.CircleI,
							tokens.Color.Content.Default,
							"user-info-panel-joined",
							3
						)
						else nil,
				}
			)
			else nil,
	})
end

return React.memo(UserInfoPanelView)