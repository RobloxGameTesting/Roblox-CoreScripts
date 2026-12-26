local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local BackButton = require(AvatarExperienceInspectAndBuy.Components.Common.BackButton)
local ViewType = require(AvatarExperienceInspectAndBuy.Enums.ViewType)
local BuyActionBarLayout = require(AvatarExperienceInspectAndBuy.Components.ItemsView.BuyActionBarLayout)
local BuyActionBar = require(AvatarExperienceInspectAndBuy.Components.Common.BuyActionBar)
local Types = require(AvatarExperienceInspectAndBuy.Types)
local getTryOnBackgroundImage = require(AvatarExperienceInspectAndBuy.Utils.getTryOnBackgroundImage)

local FFlagAXInspectAndBuyAvatarBackground = require(parent.AvatarExperienceFlags).FFlagAXInspectAndBuyAvatarBackground

local function ViewportLayout(props)
	local isWideLandscape = props.view == ViewType.WideLandscape
	local onBackButtonClick = props.backButtonProps and props.backButtonProps.onBackButtonClick
	local tokens = useTokens()
	local backgroundImageUrl = if FFlagAXInspectAndBuyAvatarBackground then props.backgroundImageUrl else nil

	return React.createElement("Frame", {
		Size = props.Size,
		AutomaticSize = props.AutomaticSize,
		BackgroundTransparency = 1,
	}, {
		BackButton = if not isWideLandscape and props.backButtonProps
			then React.createElement(BackButton, {
				onBackButtonClick = onBackButtonClick,
				Position = props.backButtonProps and props.backButtonProps.Position
					or UDim2.new(0, tokens.Padding.Small, 0, tokens.Padding.Small),
			})
			else nil,

		InnerView = React.createElement(Foundation.View, { Size = UDim2.new(1, 0, 1, 0) }, {
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalFlex = if isWideLandscape then Enum.UIFlexAlignment.SpaceBetween else nil,
			}),

			Thumbnail = if not props.tryOnState.isTryOnEnabled
				then React.createElement(Foundation.View, {
					Size = props.viewportProps and props.viewportProps.Size or UDim2.new(0, 200, 0, 200),
					LayoutOrder = 1,
				}, {
					Background = if backgroundImageUrl
						then React.createElement(Foundation.Image, {
							Image = backgroundImageUrl,
							ScaleType = Enum.ScaleType.Crop,
							tag = "size-full radius-medium",
							ZIndex = 1,
							testId = "inspect-and-buy-viewport-background",
						})
						else nil,

					ImageLabel = React.createElement("ImageLabel", {
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
						Image = props.thumbnailUrl,
						ScaleType = props.viewportProps and props.viewportProps.ScaleType or Enum.ScaleType.Fit,
						ZIndex = if backgroundImageUrl then 2 else nil,
					}),
					UIFlexItem = if isWideLandscape
						then React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill })
						else nil,

					UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
						AspectRatio = props.viewportProps and props.viewportProps.AspectRatio or 1,
					}),
					UIPadding = if props.thumbnailPadding
						then React.createElement("UIPadding", {
							PaddingLeft = props.thumbnailPadding.left,
							PaddingRight = props.thumbnailPadding.right,
							PaddingTop = props.thumbnailPadding.top,
							PaddingBottom = props.thumbnailPadding.bottom,
						})
						else nil,
				})
				else nil,

			ViewportContainer = React.createElement(Foundation.View, {
				tag = "padding-top-medium",
				Size = props.viewportProps and props.viewportProps.Size or UDim2.new(0, 200, 0, 200),
				LayoutOrder = 1,
				Visible = props.tryOnState.isTryOnEnabled,
			}, {
				UIFlexItem = if isWideLandscape
					then React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill })
					else nil,

				UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
					AspectRatio = props.viewportProps and props.viewportProps.AspectRatio or 1,
				}),
				TryOnBackground = if FFlagAXInspectAndBuyAvatarBackground and props.tryOnState.isTryOnEnabled
					then React.createElement(Foundation.Image, {
						Image = getTryOnBackgroundImage(props.tryOnState.tryOnItem),
						ScaleType = Enum.ScaleType.Crop,
						tag = "size-full radius-medium",
						ZIndex = 0,
						testId = "inspect-and-buy-try-on-background",
					})
					else nil,

				Viewport = props.renderTryOnViewport(props.tryOnState.tryOnItem),
			}),
			BuyActionBarLayout = if isWideLandscape and props.buyActionBarProps
				then React.createElement(BuyActionBarLayout, {
					enableTopBorder = true,
					Size = UDim2.new(1, 0, 0, tokens.Size.Size_1900),
					buyActionBarProps = props.buyActionBarProps,
					purchaseButtonProps = props.buyActionBarProps.purchaseButtonProps,
				})
				else nil,
		}),
	})
end

return ViewportLayout