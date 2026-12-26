local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local BackButton = require(AvatarExperienceInspectAndBuy.Components.Common.BackButton)
local BuyActionBar = require(AvatarExperienceInspectAndBuy.Components.Common.BuyActionBar)

local Types = require(AvatarExperienceInspectAndBuy.Types)

local FFlagAXIaBPlusExclusiveUpsell = require(parent.AvatarExperienceFlags).FFlagAXIaBPlusExclusiveUpsell

local function ItemHeader(props)
	local tokens = useTokens()
	return React.createElement(Foundation.View, {
		tag = "auto-xy size-full-0",
		LayoutOrder = props.LayoutOrder,
	}, {
		UIPadding = if props.padding
			then React.createElement("UIPadding", {
				PaddingLeft = props.padding.left,
				PaddingRight = props.padding.right,
				PaddingTop = props.padding.top,
				PaddingBottom = props.padding.bottom,
			})
			else nil,

		UIListLayout = if props.purchaseButtonProps
			then React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween,
			})
			else nil,

		InnerFrame = React.createElement(Foundation.View, {
			tag = "auto-xy col align-y-center",
			Size = UDim2.new(1, 0, 0, 0),
		}, {
			BackButton = if props.onBackButtonClick
				then React.createElement(BackButton, {
					onBackButtonClick = props.onBackButtonClick,
					LayoutOrder = 1,
				})
				else nil,

			HeaderAndSubheader = React.createElement(
				Foundation.View,
				{ tag = "auto-xy col", LayoutOrder = 2 },
				{
					UIPadding = if props.onBackButtonClick
						then React.createElement("UIPadding", {
							PaddingLeft = UDim.new(0, tokens.Padding.Large),
						})
						else nil,

					Header = if props.header then props.header else nil,
					Subheader = if props.subheader then props.subheader else nil,
				}
			),
		}),
		BuyButton = if props.purchaseButtonProps
			then React.createElement(Foundation.Button, {
				size = Foundation.Enums.InputSize.Medium,
				width = if FFlagAXIaBPlusExclusiveUpsell and props.purchaseButtonProps.fitText
					then nil
					else UDim.new(0, tokens.Size.Size_3000),
				text = props.purchaseButtonProps.purchaseButtonText,
				variant = props.purchaseButtonProps.variant,
				isDisabled = props.purchaseButtonProps.isDisabled,
				onActivated = props.purchaseButtonProps.onPurchase,
				testId = if FFlagAXIaBPlusExclusiveUpsell then props.purchaseButtonProps.testId else nil,
				LayoutOrder = 2,
			})
			else nil,
	})
end

return ItemHeader