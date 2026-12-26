local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local useAddPrivateServerMemberConfirmationViewModel = require(script.Parent.useAddPrivateServerMemberConfirmationViewModel)

local Dialog = Foundation.Dialog
local Text = Foundation.Text
local ButtonVariant = Foundation.Enums.ButtonVariant
local DialogSize = Foundation.Enums.DialogSize

local function AddPrivateServerMemberConfirmationView(props)
	local user = useLocalization({ user = "Feature.Squads.Description.User" }).user
	local displayName = props.displayName or user
	local localization = useLocalization({
		title = { "Feature.PrivateServers.Label.AddPlayerToYourPrivateServer", player = displayName },
		description = {
			"Feature.PrivateServers.Description.AddPlayerToYourPrivateServer",
			username = displayName,
		},
		addAndInvite = "Feature.PrivateServers.Action.AddAndInvite",
		cancel = "CommonUI.Controls.Action.Cancel",
		somethingWentWrong = "CommonUI.Messages.Response.SomethingWentWrong",
	})

	return React.createElement(Dialog.Root, {
		testId = "--game-invite-dialog-add-private-server-member",
		size = DialogSize.Medium,
		hasBackdrop = true,
		disablePortal = false,
		onClose = props.onCancel,
	}, {
		Title = React.createElement(Dialog.Title, { text = localization.title }),
		Content = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				Description = React.createElement(Dialog.Text, {
					Text = localization.description,
					LayoutOrder = 1,
				}),
				Error = if props.hasAddFailed
					then React.createElement(Text, {
						testId = "--game-invite-text-add-private-server-member-error",
						Text = localization.somethingWentWrong,
						tag = "size-full-0 auto-y text-body-medium text-wrap content-system-alert",
						LayoutOrder = 2,
					})
					else nil,
			}
		),

		Actions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = localization.addAndInvite,
					variant = ButtonVariant.Emphasis,
					isDisabled = props.isAdding,
					onActivated = props.onConfirm,
				},
				{
					text = localization.cancel,
					variant = ButtonVariant.Standard,
					isDisabled = props.isAdding,
					onActivated = props.onCancel,
				},
			},
		}),
	})
end

return AddPrivateServerMemberConfirmationView