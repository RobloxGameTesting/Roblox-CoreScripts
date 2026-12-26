local MomentsCreationFlow = script:FindFirstAncestor("MomentsCreationFlow")
local parent = MomentsCreationFlow.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog

local CreationFlowContext = require(MomentsCreationFlow.Context.CreationFlowContext)
local CreationFlowLocalization = require(MomentsCreationFlow.Enums.CreationFlowLocalization)

local function ExitConfirmationDialog(p)
	local creationFlow = React.useContext(CreationFlowContext)

	return React.createElement(Dialog.Root, {
		disablePortal = false,
		size = Foundation.Enums.DialogSize.Medium,
		hasBackdrop = true,
	}, {
		DialogTitle = React.createElement(Dialog.Title, {
			text = creationFlow.getLocalization(CreationFlowLocalization.LeaveMomentCreationTitle),
			LayoutOrder = 1,
		}),
		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				DialogText = React.createElement(Dialog.Text, {
					Text = creationFlow.getLocalization(CreationFlowLocalization.LeaveMomentCreationBody),
				}),
			}
		),
		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = creationFlow.getLocalization(CreationFlowLocalization.GeneralCtaLeave),
					variant = Foundation.Enums.ButtonVariant.Emphasis,
					onActivated = p.onConfirm,
				},
				{
					text = creationFlow.getLocalization(CreationFlowLocalization.GeneralCtaCancel),
					variant = Foundation.Enums.ButtonVariant.Standard,
					onActivated = p.onCancel,
				},
			},
		}),
	})
end

return ExitConfirmationDialog