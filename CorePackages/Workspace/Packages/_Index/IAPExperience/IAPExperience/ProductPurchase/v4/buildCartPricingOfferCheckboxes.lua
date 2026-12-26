local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local OfferCheckboxRow = require(script.Parent.OfferCheckboxRow)

local useCartPricing = require(script.Parent.useCartPricing)

local function buildCartPricingOfferCheckboxes(p)
	local cartPricing = p.cartPricing
	local children = {}

	if not cartPricing.showCartOfferUi then
		return children
	end

	for layoutOrder, cartPricingOffer in cartPricing.cartPricingOffers do
		local offerId = cartPricingOffer.offerId
		children["CartPricingOffer_" .. offerId] = React.createElement(OfferCheckboxRow, {
			LayoutOrder = layoutOrder,
			label = cartPricingOffer.localizedDescription,
			isChecked = cartPricingOffer.selected,
			isDisabled = p.isDisabled,
			expirationTimeUtc = cartPricingOffer.expirationTimeUtc,
			onActivated = function()
				cartPricing.toggleCartPricingOffer(offerId)
			end,
		})
	end

	return children
end

return buildCartPricingOfferCheckboxes