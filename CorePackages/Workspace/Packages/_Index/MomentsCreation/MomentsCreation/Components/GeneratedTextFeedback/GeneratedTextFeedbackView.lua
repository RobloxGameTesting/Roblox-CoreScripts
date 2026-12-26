local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local IconButton = Foundation.IconButton
local Text = Foundation.Text
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local IconVariant = Foundation.Enums.IconVariant
local InputSize = Foundation.Enums.InputSize

local TextFeedbackReasonDialog = require(MomentsCreation.Components.Dialogs.TextFeedbackReasonDialog)

local GetFFlagMomentsGeneratedTextDisclosureWrap = require(MomentsCreation.Flags.GetFFlagMomentsGeneratedTextDisclosureWrap)

local function GeneratedTextFeedbackView(props)
	if not props.visible then
		return nil
	end

	local tag = GetFFlagMomentsGeneratedTextDisclosureWrap
		and "size-full-0 auto-y text-body-small text-wrap text-align-x-center text-align-y-top content-neutral"
		or "size-full-0 auto-y text-body-small text-align-x-center text-align-y-top content-neutral"
	return React.createElement(React.Fragment, nil, {
		Feedback = React.createElement(View, {
			LayoutOrder = props.layoutOrder,
			tag = "col align-x-center gap-small size-full-0 auto-y",
		}, {
			Disclosure = React.createElement(Text, {
				LayoutOrder = 1,
				tag = tag,
				Text = props.disclosureText,
			}),
			Icons = React.createElement(
				View,
				{ LayoutOrder = 2, tag = "row align-x-center align-y-center gap-small auto-xy" },
				{
					ThumbsUp = React.createElement(IconButton, {
						LayoutOrder = 1,
						icon = if props.selectedAction == "thumbs_up"
							then { name = IconName.ThumbUp, variant = IconVariant.Filled }
							else IconName.ThumbUp,
						onActivated = props.onThumbsUp,
						size = InputSize.Small,
						variant = ButtonVariant.Utility,
						testId = "generated-text-feedback-thumbs-up",
					}),
					ThumbsDown = React.createElement(IconButton, {
						LayoutOrder = 2,
						icon = if props.selectedAction == "thumbs_down"
							then { name = IconName.ThumbDown, variant = IconVariant.Filled }
							else IconName.ThumbDown,
						onActivated = props.onThumbsDown,
						size = InputSize.Small,
						variant = ButtonVariant.Utility,
						testId = "generated-text-feedback-thumbs-down",
					}),
				}
			),
		}),
		ReasonDialog = if props.showReasonDialog
			then React.createElement(TextFeedbackReasonDialog, {
				onNotHelpful = props.onNotHelpful,
				onPolicyViolation = props.onPolicyViolation,
				onDismiss = props.onDismissDialog,
			})
			else nil,
	})
end

return GeneratedTextFeedbackView