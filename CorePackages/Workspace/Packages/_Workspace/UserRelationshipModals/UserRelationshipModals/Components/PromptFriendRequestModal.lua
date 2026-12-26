local UserRelationshipModals = script:FindFirstAncestor("UserRelationshipModals")
local parent = UserRelationshipModals.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local ButtonVariant = Foundation.Enums.ButtonVariant

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local UserTile = require(parent.UserTile)
local userTile = UserTile.UserTile
local LayoutMode = UserTile.LayoutMode
local defineFastInt = game:DefineFastInt("PromptFriendRequestModalInputDelayMs", 1000)

local function PromptFriendRequestModal(props)
	local localization = useLocalization({
		titleText = "InGame.FriendPlayerPrompt.Title.SendFriendRequest.FriendsRename",
		sendText = "InGame.FriendPlayerPrompt.Action.Send",
	})

	return React.createElement(Dialog.Root, {
		size = DialogSize.Medium,
		onClose = props.onClose,
	}, {
		DialogTitle = React.createElement(Dialog.Title, { text = localization.titleText }),
		Avatar = React.createElement(
			Foundation.View,
			{ tag = "row align-x-center size-full-3000", LayoutOrder = 2 },
			{
				UserTile = React.createElement(userTile, {
					userId = props.userId,
					title = props.displayName,
					subtitle = "@" .. props.username,
					layoutMode = LayoutMode.compact,
				}),
			}
		),
		Buffer = React.createElement(Foundation.View, {
			tag = "size-full-500",
			LayoutOrder = 3,
		}),
		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 4,
			actions = {
				{
					text = localization.sendText,
					variant = ButtonVariant.Emphasis,
					onActivated = props.onSendClicked,
					inputDelay = if props.inputDelay == nil then defineFastInt / 1000 else props.inputDelay,
				},
			},
		}),
	})
end

return PromptFriendRequestModal