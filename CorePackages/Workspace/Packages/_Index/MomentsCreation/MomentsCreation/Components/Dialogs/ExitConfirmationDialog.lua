local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local FFlagMomentsCreateAvatarPosts = require(parent.SharedFlags).FFlagMomentsCreateAvatarPosts

local Dialog = Foundation.Dialog
local useLocalization = Localization.Hooks.useLocalization

local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)
local creationFlowStrings = require(MomentsCreation.creationFlowStrings)

local function ExitConfirmationDialog(props)
	local creationFlowStrings2 = useCreationFlowStrings()

	local localization
	if FFlagMomentsCreateAvatarPosts then
		localization = useLocalization({
			body = props.bodyLocalizationKey or creationFlowStrings.LeaveMomentCreationBody,
		})
	end

	return React.createElement(Dialog.Root, {
		disablePortal = false,
		size = Foundation.Enums.DialogSize.Medium,
		hasBackdrop = true,
	}, {
		DialogTitle = React.createElement(Dialog.Title, {
			text = creationFlowStrings2.LeaveMomentCreationTitle,
			LayoutOrder = 1,
		}),
		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				DialogText = React.createElement(Dialog.Text, {
					Text = if FFlagMomentsCreateAvatarPosts
						then localization.body
						else creationFlowStrings2.LeaveMomentCreationBody,
				}),
			}
		),
		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,

			actions = {
				{
					text = creationFlowStrings2.GeneralCtaLeave,
					variant = Foundation.Enums.ButtonVariant.Emphasis,
					onActivated = props.onConfirm,
				},
				{
					text = creationFlowStrings2.GeneralCtaCancel,
					variant = Foundation.Enums.ButtonVariant.Standard,
					onActivated = props.onCancel,
				},
			},
		}),
	})
end

return ExitConfirmationDialog