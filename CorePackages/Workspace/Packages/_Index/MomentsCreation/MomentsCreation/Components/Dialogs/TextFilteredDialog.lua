local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Dialog = Foundation.Dialog

local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)

local function TextFilteredDialog(p)
	local creationFlowStrings = useCreationFlowStrings()

	return React.createElement(Dialog.Root, {
		size = Foundation.Enums.DialogSize.Medium,
		hasBackdrop = true,
	}, {
		DialogTitle = React.createElement(Dialog.Title, {
			text = creationFlowStrings.StayFriendlyModeration,
			LayoutOrder = 1,
		}),
		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				DialogText = React.createElement(Dialog.Text, {
					Text = creationFlowStrings.CommunityStandardsText,
				}),
			}
		),
		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = creationFlowStrings.GeneralCtaOk,
					variant = Foundation.Enums.ButtonVariant.Emphasis,
					onActivated = p.onConfirm,
				},
			},
		}),
	})
end

return TextFilteredDialog