local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local useLocalization = Localization.Hooks.useLocalization

local escapeRichText = require(AvatarWorkshop.Utils.escapeRichText)

local Dialog = Foundation.Dialog
local ButtonVariant = Foundation.Enums.ButtonVariant
local DialogSize = Foundation.Enums.DialogSize
local Orientation = Foundation.Enums.Orientation

local function AddAvatarFirstDialog(props)
	local localization = useLocalization({
		title = "Feature.AvatarWorkshop.Heading.AddAvatarFirst",
		body = { "Feature.AvatarWorkshop.Description.AddAvatarFirst", gameName = escapeRichText(props.gameName) },
		add = "Feature.AvatarWorkshop.Action.AddAvatar",
		cancel = "CommonUI.Controls.Action.Cancel",
	})

	local props2 = {
		orientation = Orientation.Vertical,
		actions = {
			{
				text = localization.add,
				variant = ButtonVariant.Emphasis,
				onActivated = props.onConfirm,
			},
			{
				text = localization.cancel,
				variant = ButtonVariant.Standard,
				onActivated = props.onCancel,
			},
		},
		LayoutOrder = 1,
	}

	return React.createElement(Dialog.Root, {
		disablePortal = false,
		size = DialogSize.Small,
		hasBackdrop = true,
		onClose = props.onCancel,
		testId = "avatar-workshop-add-avatar-first-dialog",
	}, {
		DialogTitle = React.createElement(Dialog.Title, { text = localization.title }),
		DialogContent = React.createElement(Dialog.Content, nil, {
			DialogText = React.createElement(Dialog.Text, { Text = localization.body }),
		}),
		DialogActions = React.createElement(Dialog.Actions, props2),
	})
end

return AddAvatarFirstDialog