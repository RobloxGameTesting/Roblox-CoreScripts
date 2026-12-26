local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local Dialog = Foundation.Dialog

local ButtonVariant = Foundation.Enums.ButtonVariant
local DialogSize = Foundation.Enums.DialogSize

local function PrivateInviteAddErrorDialog(props)
	local localization = useLocalization({
		action = LocalizationStrings.PRIVATE_INVITES_ADD_ERROR_ACTION,
		body = LocalizationStrings.PRIVATE_INVITES_ADD_ERROR,
		title = LocalizationStrings.PRIVATE_INVITES_ADD_ERROR_TITLE,
	})

	return React.createElement(Dialog.Root, {
		onClose = props.onDismiss,
		size = DialogSize.Small,
		testId = "build-private-invite-add-error-dialog",
	}, {
		Title = React.createElement(Dialog.Title, {
			LayoutOrder = 1,
			text = localization.title,
		}),
		Content = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				Body = React.createElement(Dialog.Text, { Text = localization.body }),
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

return PrivateInviteAddErrorDialog