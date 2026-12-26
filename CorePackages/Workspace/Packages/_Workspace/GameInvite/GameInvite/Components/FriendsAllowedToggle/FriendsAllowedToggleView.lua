local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local useFriendsAllowedToggleViewModel = require(script.Parent.useFriendsAllowedToggleViewModel)

local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local Toggle = Foundation.Toggle
local IconSize = Foundation.Enums.IconSize

local function FriendsAllowedToggleView(props)
	local localization = useLocalization({
		title = "Feature.PrivateServers.Label.LetAllFriendsJoin",
		description = "Feature.PrivateServers.Description.AnyFriendCanJoin",
		somethingWentWrong = "CommonUI.Messages.Response.SomethingWentWrong",
	})
	local onHeightChanged = props.onHeightChanged
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		onHeightChanged(guiObject.AbsoluteSize.Y)
	end, { onHeightChanged })

	return React.createElement(View, {
		tag = "row size-full-0 auto-y padding-x-xxlarge",
		LayoutOrder = props.layoutOrder,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}, {
		Card = React.createElement(
			View,
			{ tag = "row align-y-center gap-large size-full-0 auto-y padding-large radius-medium bg-surface-300" },
			{
				Icon = React.createElement(Icon, {
					name = "two-people",
					size = IconSize.Large,
					LayoutOrder = 1,
				}),
				Text = React.createElement(
					View,
					{ tag = "col fill gap-xxsmall auto-y", LayoutOrder = 2 },
					{
						Title = React.createElement(Text, {
							Text = localization.title,
							tag = "auto-xy text-title-medium content-emphasis",
							LayoutOrder = 1,
						}),
						Description = React.createElement(Text, {
							Text = localization.description,
							tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
							LayoutOrder = 2,
						}),
						Error = if props.hasSaveFailed
							then React.createElement(Text, {
								testId = "--game-invite-text-friends-allowed-error",
								Text = localization.somethingWentWrong,
								tag = "auto-xy text-body-medium content-system-alert",
								LayoutOrder = 3,
							})
							else nil,
					}
				),

				Toggle = React.createElement(Toggle, {
					testId = "--game-invite-toggle-friends-allowed",
					label = "",
					isChecked = props.isChecked,
					isDisabled = props.isDisabled,
					onActivated = props.onActivated,
					LayoutOrder = 3,
				}),
			}
		),
	})
end

return FriendsAllowedToggleView