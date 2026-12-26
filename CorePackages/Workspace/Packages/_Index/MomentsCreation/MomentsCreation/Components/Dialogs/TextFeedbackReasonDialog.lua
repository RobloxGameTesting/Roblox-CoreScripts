local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)

local Dialog = Foundation.Dialog
local Text = Foundation.Text
local useLocalization = Localization.Hooks.useLocalization

local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)

local options = {
	title = "Feature.Moments.Title.GenerateTextFeedbackReason",
	notHelpful = "Feature.Moments.Action.GenerateTextFeedbackNotHelpful",
	policy = "Feature.Moments.Action.GenerateTextFeedbackPolicy",
}

local function TextFeedbackReasonDialog(props)
	local creationFlowStrings = useCreationFlowStrings()
	local localization = useLocalization(options)

	return React.createElement(
		Dialog.Root,
		{
			size = Foundation.Enums.DialogSize.Small,
			hasBackdrop = true,
			disablePortal = false,
		},
		{
			DialogTitle = React.createElement(Text, {
				LayoutOrder = 1,
				tag = "size-full-0 auto-y text-heading-small text-wrap text-align-x-center content-emphasis",
				Text = localization.title,
			}),
			DialogActions = React.createElement(Dialog.Actions, {
				LayoutOrder = 2,
				orientation = Foundation.Enums.Orientation.Vertical,
				actions = {
					{
						text = localization.notHelpful,
						variant = Foundation.Enums.ButtonVariant.Standard,
						onActivated = props.onNotHelpful,
					},
					{
						text = localization.policy,
						variant = Foundation.Enums.ButtonVariant.Standard,
						onActivated = props.onPolicyViolation,
					},
					{
						text = creationFlowStrings.GeneralCtaCancel,
						variant = Foundation.Enums.ButtonVariant.Standard,
						onActivated = props.onDismiss,
					},
				},
			}),
		}
	)
end

return TextFeedbackReasonDialog