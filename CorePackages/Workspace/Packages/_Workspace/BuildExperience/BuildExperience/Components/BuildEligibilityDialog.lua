local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local useBuildPageEligibility = require(BuildExperience.useBuildPageEligibility)

local ButtonVariant = Foundation.Enums.ButtonVariant
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize

local function BuildEligibilityDialog(props)
	local localization = useLocalization({
		dialogAction = LocalizationStrings.BUILD_ELIGIBILITY_DIALOG_ACTION,
		errorDescription = LocalizationStrings.BUILD_ELIGIBILITY_ERROR_DESCRIPTION,
		errorTitle = LocalizationStrings.BUILD_ELIGIBILITY_ERROR_TITLE,
		ineligibleDescription = LocalizationStrings.BUILD_ELIGIBILITY_INELIGIBLE_DESCRIPTION,
		ineligibleTitle = LocalizationStrings.BUILD_ELIGIBILITY_INELIGIBLE_TITLE,
	})
	local isIneligible = props.variant == useBuildPageEligibility.Status.Ineligible
	local title = if isIneligible then localization.ineligibleTitle else localization.errorTitle
	local description = if isIneligible then localization.ineligibleDescription else localization.errorDescription

	return React.createElement(Dialog.Root, {
		size = DialogSize.Small,
		testId = "build-eligibility-dialog",
	}, {
		Title = React.createElement(Dialog.Title, {
			LayoutOrder = 1,
			text = title,
		}),
		Content = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				Description = React.createElement(Dialog.Text, { Text = description }),
			}
		),
		Actions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = localization.dialogAction,
					variant = ButtonVariant.Emphasis,
					onActivated = props.onDismiss,
				},
			},
		}),
	})
end

return BuildEligibilityDialog