local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)

local Dialog = Foundation.Dialog
local useLocalization = Localization.Hooks.useLocalization

local options = {
	title = "Feature.Moments.Label.MomentUnavailable",
	body = "Feature.Moments.Label.MomentUnavailableDefault",
	ok = "Feature.Moments.Action.Ok",
}

local function MomentUnavailableDialog(props)
	local localization = useLocalization(options)

	return React.createElement(Dialog.Root, {
		disablePortal = false,
		size = Foundation.Enums.DialogSize.Medium,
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
			actions = {
				{
					text = localization.ok,
					variant = Foundation.Enums.ButtonVariant.Standard,
					onActivated = props.onDismiss,
				},
			},
		}),
	})
end

return MomentUnavailableDialog