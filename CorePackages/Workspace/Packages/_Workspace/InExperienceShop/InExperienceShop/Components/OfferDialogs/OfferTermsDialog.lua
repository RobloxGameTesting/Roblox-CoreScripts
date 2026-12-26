local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local InExperienceOffers = require(parent.InExperienceOffers)

local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local ButtonVariant = Foundation.Enums.ButtonVariant

local function OfferTermsDialog(props)
	local terms = props.terms

	return React.createElement(Dialog.Root, {
		size = DialogSize.Medium,
		hasBackdrop = true,
		disablePortal = false,
		onClose = props.onClose,
	}, {
		Title = React.createElement(Dialog.Title, {
			text = terms.title,
			LayoutOrder = 1,
		}),

		Content = React.createElement(Dialog.Content, { LayoutOrder = 2 }, {
			BodyText = React.createElement(Dialog.Text, { Text = terms.body }),
		}),

		Actions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = terms.buttonText,
					variant = ButtonVariant.Emphasis,
					onActivated = props.onClose,
				},
			},
		}),
	})
end

return OfferTermsDialog