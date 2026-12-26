local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local AddAvatarFirstDialog = require(AvatarWorkshop.Components.AddAvatarFirstDialog.AddAvatarFirstDialog)

local ButtonVariant = Foundation.Enums.ButtonVariant
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant
local InputSize = Foundation.Enums.InputSize
local Orientation = Foundation.Enums.Orientation

local function ConfirmDialog(props)
	local onCancel = props.onCancel
	local props2 = {
		orientation = Orientation.Vertical,
		actions = {
			{
				text = props.confirmText,
				variant = ButtonVariant.Emphasis,
				onActivated = props.onConfirm,
			},
			{
				text = props.cancelText,
				variant = ButtonVariant.Standard,
				onActivated = onCancel,
			},
		},
		LayoutOrder = 1,
	}

	return React.createElement(Dialog.Root, {
		disablePortal = false,
		size = DialogSize.Small,
		hasBackdrop = true,
		onClose = onCancel,
	}, {
		DialogTitle = React.createElement(Dialog.Title, { text = props.confirmTitle }),
		DialogContent = React.createElement(Dialog.Content, nil, {
			DialogText = React.createElement(Dialog.Text, { Text = props.confirmBody }),
		}),
		DialogActions = React.createElement(Dialog.Actions, props2),
	})
end

local function PinAvatarView(props)
	return React.createElement(
		Foundation.View,
		{ tag = "auto-xy" },
		{
			PinButton = if props.isPinVisible
				then React.createElement(Foundation.IconButton, {
					icon = {
						name = IconName.Pin,
						variant = if props.isPinned then IconVariant.Filled else IconVariant.Regular,
					},
					isDisabled = props.isPinDisabled,
					size = InputSize.Medium,
					variant = ButtonVariant.Standard,
					onActivated = props.onPinActivated,
					testId = "--avatar-workshop-pin-avatar-button",
				})
				else nil,

			ConfirmDialog = if props.isConfirmOpen then React.createElement(ConfirmDialog, props) else nil,

			AddAvatarFirstDialog = if props.isAddFirstOpen
				then React.createElement(AddAvatarFirstDialog, {
					gameName = props.addFirstGameName,
					onConfirm = props.onAddFirstConfirm,
					onCancel = props.onAddFirstCancel,
				})
				else nil,
		}
	)
end

return PinAvatarView