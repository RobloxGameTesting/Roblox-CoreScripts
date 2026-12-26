local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local InExperienceOffers = require(parent.InExperienceOffers)
local useRemainingTimeText = InExperienceOffers.Hooks.useRemainingTimeText

local useOfferModalText = require(InExperienceShop.Hooks.useOfferModalText)

local Dialog = Foundation.Dialog
local View = Foundation.View
local Text = Foundation.Text
local DialogSize = Foundation.Enums.DialogSize
local ButtonVariant = Foundation.Enums.ButtonVariant

local function OfferDetailsDialog(props)
	local modal = props.modal
	local hasTermsAndConditions = modal.termsAndConditions ~= nil

	local remainingTimeText = useRemainingTimeText(props.expirationTimeInUTC)
	local offerModalText = useOfferModalText(modal.body, remainingTimeText)

	return React.createElement(Dialog.Root, {
		size = DialogSize.Medium,
		hasBackdrop = true,
		disablePortal = false,
		onClose = props.onClose,
	}, {
		Title = React.createElement(Dialog.Title, {
			text = modal.title,
			LayoutOrder = 1,
		}),

		Content = React.createElement(Dialog.Content, { LayoutOrder = 2 }, {
			Body = React.createElement(
				View,
				{ tag = "col gap-small size-full-0 auto-y" },
				{
					BodyText = React.createElement(Dialog.Text, {
						Text = offerModalText.bodyText,
						LayoutOrder = 1,
					}),

					ViewTermsLink = if hasTermsAndConditions
						then React.createElement(Text, {
							tag = "auto-xy text-body-medium text-wrap text-align-x-left content-muted",

							Text = `<u>{offerModalText.viewTermsText}</u>`,
							RichText = true,
							onActivated = props.onViewTerms,
							LayoutOrder = 2,
							testId = "OfferViewTermsLink",
						})
						else nil,
				}
			),
		}),

		Actions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = modal.buttonText,
					variant = ButtonVariant.Emphasis,
					onActivated = props.onShopNow,
				},
			},
		}),
	})
end

return OfferDetailsDialog