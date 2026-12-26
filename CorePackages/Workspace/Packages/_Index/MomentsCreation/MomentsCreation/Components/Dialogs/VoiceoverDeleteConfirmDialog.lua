local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)

local Dialog = Foundation.Dialog
local useLocalization = Localization.Hooks.useLocalization

local function VoiceoverDeleteConfirmDialog(props)
	local localization = useLocalization({
		title = "Feature.Moments.Label.DeleteVoiceoverTitle",
		body = "Feature.Moments.Label.DeleteVoiceoverBody",
		delete = "Feature.Moments.Action.Delete",
		cancel = "Feature.Moments.Action.Cancel",
	})
	return React.createElement(Dialog.Root, {
		size = Foundation.Enums.DialogSize.Small,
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
			orientation = Foundation.Enums.Orientation.Vertical,
			actions = {
				{
					text = localization.delete,
					variant = Foundation.Enums.ButtonVariant.Alert,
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

return VoiceoverDeleteConfirmDialog