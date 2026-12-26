local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SharedFlags = require(parent.SharedFlags)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local getIconRichText = Foundation.Utility.getIconRichText

local FFlagAXMISWithBlackbird = SharedFlags.FFlagAXMISWithBlackbird

local function CheckoutTotalLines(props)
	local localization = useLocalization({
		totalItemsLabel = {
			"Feature.Catalog.Label.TotalItemsParenthesis",
			itemCount = props.itemCount,
		},
	})

	return React.createElement(Foundation.View, {
		tag = "size-full-0 auto-y col gap-small",
		LayoutOrder = if FFlagAXMISWithBlackbird then props.LayoutOrder else nil,
	}, {
		TotalLine = React.createElement(
			Foundation.View,
			{ tag = "size-full-0 auto-y fill flex-between items-center row gap-small" },
			{
				ItemCount = React.createElement(Foundation.Text, {
					tag = "auto-xy text-title-medium content-emphasis",
					Text = localization.totalItemsLabel,
					LayoutOrder = 1,
				}),
				TotalPrice = React.createElement(
					Foundation.View,
					{ tag = "auto-xy row items-center gap-small", LayoutOrder = 2 },
					{
						OriginalPrice = if props.totalPrice and props.totalOriginalPrice and props.totalPrice < props.totalOriginalPrice
							then React.createElement(Foundation.Text, {
								tag = "auto-xy text-title-small content-muted",
								Text = "<s>"
									.. `{getIconRichText(Foundation.Enums.IconName.Robux)} {props.totalOriginalPrice}`
									.. "</s>",
								LayoutOrder = 1,
								RichText = true,
							})
							else nil,

						TotalPriceText = React.createElement(Foundation.Text, {
							tag = "auto-xy text-title-medium content-emphasis",
							Text = `{getIconRichText(Foundation.Enums.IconName.Robux)} {props.totalPrice}`,
							LayoutOrder = 2,
							RichText = true,
						}),
					}
				),
			}
		),
	})
end

return CheckoutTotalLines