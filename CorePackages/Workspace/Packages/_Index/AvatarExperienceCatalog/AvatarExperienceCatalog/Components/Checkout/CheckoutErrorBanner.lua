local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local useLocalization = require(parent.Localization).Hooks.useLocalization

local function CheckoutErrorBanner(props)
	local localization = useLocalization({
		checkoutErrorTitleSingular = "Feature.Catalog.Title.Checkout.PurchaseFailedSingular",
		checkoutErrorTitlePlural = {
			"Feature.Catalog.Title.Checkout.PurchaseFailedPlural",
			count = props.erroredItemCount,
		},
		checkoutErrorDescription = "Feature.Catalog.Message.Checkout.PurchaseFailed",
	})

	return React.createElement(
		Foundation.View,
		{
			tag = "size-full-0 auto-y row gap-medium bg-surface-200 items-center radius-medium padding-large",
			testId = "CheckoutErrorBanner",
		},
		{
			CheckoutErrorIcon = React.createElement(Foundation.Icon, {
				name = Foundation.Enums.IconName.TriangleExclamation,
				variant = Foundation.Enums.IconVariant.Filled,
				size = Foundation.Enums.InputSize.Large,
			}),
			CheckoutTextRows = React.createElement(
				Foundation.View,
				{ tag = "size-full-0 col gap-small fill auto-y" },
				{
					CheckoutErrorTitle = React.createElement(Foundation.Text, {
						tag = "size-full-0 auto-y text-wrap fill text-label-medium text-align-x-left content-emphasis",
						Text = if props.erroredItemCount == 1
							then localization.checkoutErrorTitleSingular
							else localization.checkoutErrorTitlePlural,
					}),
					CheckoutErrorDescription = React.createElement(Foundation.Text, {
						tag = "size-full-0 auto-y text-wrap fill text-body-medium text-align-x-left content-default",
						Text = localization.checkoutErrorDescription,
					}),
				}
			),
		}
	)
end

return React.memo(CheckoutErrorBanner)