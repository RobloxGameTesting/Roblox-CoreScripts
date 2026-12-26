local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local ButtonVariant = Foundation.Enums.ButtonVariant
local DialogSize = Foundation.Enums.DialogSize
local Orientation = Foundation.Enums.Orientation

local function GenericErrorModal(props)
	local localization = useLocalization({
		title = "Feature.Parents.Title.SomethingWentWrong",
		close = "Common.VerifiedParentalConsent.Action.Close",
	})

	return React.createElement(Dialog.Root, {
		size = DialogSize.Small,
		onClose = props.onClose,
	}, {
		Title = React.createElement(Dialog.Title, {
			LayoutOrder = 1,
			text = localization.title,
		}),
		Actions = React.createElement(Dialog.Actions, {
			LayoutOrder = 2,
			orientation = Orientation.Vertical,
			actions = {
				{
					text = localization.close,
					variant = ButtonVariant.Emphasis,
					onActivated = props.onClose,
				},
			},
		}),
	})
end

return GenericErrorModal