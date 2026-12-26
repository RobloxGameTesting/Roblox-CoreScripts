local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local PrivateInviteUserRow = require(script.Parent.PrivateInviteUserRow)

local Dialog = Foundation.Dialog
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local DialogSize = Foundation.Enums.DialogSize

local function PrivateInviteAddRejectedDialog(props)
	local localization = useLocalization({
		action = LocalizationStrings.PRIVATE_INVITES_ADD_ERROR_ACTION,
		title = LocalizationStrings.PRIVATE_INVITES_ADD_REJECTED_TITLE,
		unknownUser = LocalizationStrings.PRIVATE_INVITES_UNKNOWN_USER,
	})

	local children = {}
	for layoutOrder, userId in props.rejectedUserIds do
		children[`user-{userId}`] = React.createElement(PrivateInviteUserRow, {
			userId = userId,
			layoutOrder = layoutOrder,
			unknownText = localization.unknownUser,
		})
	end

	return React.createElement(Dialog.Root, {
		onClose = props.onDismiss,
		size = DialogSize.Small,
		testId = "build-private-invite-add-rejected-dialog",
	}, {
		Title = React.createElement(Dialog.Title, {
			LayoutOrder = 1,
			text = localization.title,
		}),
		Content = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				Users = React.createElement(
					View,
					{ tag = "col gap-xsmall size-full-0 auto-y" },
					children
				),
			}
		),
		Actions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = localization.action,
					variant = ButtonVariant.Emphasis,
					onActivated = props.onDismiss,
				},
			},
		}),
	})
end

return PrivateInviteAddRejectedDialog