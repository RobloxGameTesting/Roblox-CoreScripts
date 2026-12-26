local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local ViewType = require(AvatarExperienceInspectAndBuy.Enums.ViewType)
local BackButton = require(AvatarExperienceInspectAndBuy.Components.Common.BackButton)
local BuyActionBar = require(AvatarExperienceInspectAndBuy.Components.Common.BuyActionBar)
local SubheaderLabelPrice = require(AvatarExperienceInspectAndBuy.Components.Common.SubheaderLabelPrice)
local Types = require(AvatarExperienceInspectAndBuy.Types)

local function ItemsViewHeader(props)
	-- never runs, left out: UDim.new(0, ..)
	local tokens = useTokens()
	local isWideLandscape = props.view == ViewType.WideLandscape
	local isCompact = props.view == ViewType.Compact

	return React.createElement(Foundation.View, {
		Size = UDim2.new(1, 0, 0, props.headerHeight),
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(
				0,
				if isWideLandscape or isCompact then tokens.Padding.Medium else tokens.Margin.Large * 2
			),
			HorizontalFlex = if not isWideLandscape then Enum.UIFlexAlignment.SpaceBetween else nil,
		}),

		UIPadding = if props.padding
			then React.createElement("UIPadding", {
				PaddingLeft = props.padding.left,
				PaddingRight = props.padding.right,
				PaddingTop = props.padding.top,
				PaddingBottom = props.padding.bottom,
			})
			else nil,

		BackButton = if isWideLandscape
			then React.createElement(BackButton, {
				onBackButtonClick = props.onBackButtonClick,
				Position = UDim2.new(0, tokens.Padding.Small, 0, tokens.Padding.Small),
			})
			else nil,

		HeaderTextAndSubheader = React.createElement(
			Foundation.View,
			{ BackgroundTransparency = 1, tag = "size-0-full auto-x col align-y-center", LayoutOrder = 2 },
			{
				HeaderText = React.createElement(Foundation.Text, {
					LayoutOrder = 1,
					tag = "auto-xy text-heading-small content-emphasis text-truncate-end",
					Text = props.headerText,
				}),

				SubheaderText = if props.subheaderText and not isWideLandscape and not isCompact
					then React.createElement(SubheaderLabelPrice, {
						subheaderText = props.subheaderText,
						LayoutOrder = 2,
					})
					else nil,
			}
		),

		BuyButton = if not isWideLandscape and not isCompact
			then React.createElement(Foundation.Button, {
				size = Foundation.Enums.InputSize.Medium,
				width = UDim.new(0, tokens.Size.Size_3000),
				LayoutOrder = 3,
				text = props.purchaseButtonProps.purchaseButtonText,
				variant = Foundation.Enums.ButtonVariant.Emphasis,
				isDisabled = props.purchaseButtonProps.isDisabled,
				onActivated = props.purchaseButtonProps.onPurchase,
			})
			else nil,
	})
end

return ItemsViewHeader