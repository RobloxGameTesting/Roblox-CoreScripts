local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent
local React = require(parent.React)

local useCheckoutActionBarProps = require(AvatarExperienceCatalog.Components.Checkout.useCheckoutActionBarProps)
local CheckoutActionBar = require(AvatarExperienceCatalog.Components.Checkout.CheckoutActionBar)

local forwardRef = React.forwardRef(
	function(a, b)
		local checkoutActionBarProps = useCheckoutActionBarProps(a, b)
		return React.createElement(CheckoutActionBar, checkoutActionBarProps)
	end
)

return React.memo(forwardRef)