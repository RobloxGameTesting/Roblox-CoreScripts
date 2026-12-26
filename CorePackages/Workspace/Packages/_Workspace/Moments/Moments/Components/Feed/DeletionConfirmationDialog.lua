local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)

local Dialog = Foundation.Dialog
local useLocalization = Localization.Hooks.useLocalization

local options = {
	title = "Feature.Moments.Label.DeleteMomentTitle",
	body = "Feature.Moments.Label.DeleteMomentBody",
	delete = "Feature.Moments.Action.Delete",
	cancel = "Feature.Moments.Action.Cancel",
}

local function DeletionConfirmationDialog(props)
	local localization = useLocalization(options)

	return React.createElement(Dialog.Root, {
		disablePortal = false,
		size = Foundation.Enums.DialogSize.Medium,
		hasBackdrop = true,
	}, {
		DialogTitle = React.createElement(Dialog.Title, {
			text = localization.title,
			LayoutOrder = 1,
		}),
		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				DialogText = React.createElement(Dialog.Text, { Text = localization.body }),
			}
		),
		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = localization.delete,
					variant = Foundation.Enums.ButtonVariant.Emphasis,
					onActivated = props.onConfirm,
				},
				{
					text = localization.cancel,
					variant = Foundation.Enums.ButtonVariant.Standard,
					onActivated = props.onCancel,
				},
			},
		}),
	})
end

return DeletionConfirmationDialog