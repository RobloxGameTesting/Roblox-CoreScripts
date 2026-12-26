local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local itemDetailsUtils = require(AvatarExperienceInspectAndBuy.Utils.itemDetailsUtils)
local shouldShowPriceLabel = itemDetailsUtils.shouldShowPriceLabel
local ButtonVariant = Foundation.Enums.ButtonVariant
local PriceStatus = require(AvatarExperienceInspectAndBuy.Enums.PriceStatus)
local FFlagAXIaBPlusExclusiveUpsell = require(parent.AvatarExperienceFlags).FFlagAXIaBPlusExclusiveUpsell

local function BuyActionBar(props)
	local tokens = useTokens()

	local shouldShowPriceLabel2 = React.useMemo(function()
		return shouldShowPriceLabel(props.priceStatus)
	end, { props.priceStatus })

	return React.createElement(
		Foundation.View,
		{ tag = "size-full col gap-xsmall align-x-center padding-x-large padding-bottom-medium", LayoutOrder = 1 },
		{
			InfoFrame = if props.priceLabel
				then React.createElement(
					Foundation.View,
					{
						tag = "size-full-800 row flex-x-between align-y-center gap-small",
						BackgroundTransparency = 1,
						LayoutOrder = 1,
					},
					{
						PriceDescriptionLabel = React.createElement(Foundation.Text, {
							tag = "auto-xy text-title-medium content-emphasis text-truncate-end",
							Text = if shouldShowPriceLabel2 then props.priceLabel.leftLabel else "",
							LayoutOrder = 1,
						}),
						RobuxLabel = if shouldShowPriceLabel2
							then React.createElement(
								Foundation.View,
								{ tag = "auto-xy row align-x-left align-y-center gap-xsmall", LayoutOrder = 2 },
								{
									PriceText = React.createElement(Foundation.Text, {
										tag = "auto-xy text-body-large content-emphasis text-truncate-end",
										Text = props.priceLabel.priceInRobux,
										LayoutOrder = 2,
									}),
									Robux = React.createElement(Foundation.Icon, {
										name = "robux",
										style = tokens.Color.ActionStandard.Foreground,
										size = Foundation.Enums.IconSize.Small,
										LayoutOrder = 1,
									}),
								}
							)
							else nil,
					}
				)
				else nil,

			PurchaseButton = React.createElement(Foundation.Button, {
				size = Foundation.Enums.InputSize.Medium,
				fillBehavior = Foundation.Enums.FillBehavior.Fill,
				width = UDim.new(1, 0),
				text = props.purchaseButtonProps.purchaseButtonText,
				variant = props.purchaseButtonProps.variant,
				isDisabled = props.purchaseButtonProps.isDisabled,
				onActivated = props.purchaseButtonProps.onPurchase,
				testId = if FFlagAXIaBPlusExclusiveUpsell then props.purchaseButtonProps.testId else nil,
				LayoutOrder = 2,
			}),
		}
	)
end

return BuyActionBar