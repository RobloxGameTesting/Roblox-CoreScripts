local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local getFoundationIconName = require(script.Parent.getFoundationIconName)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local offerExpiryBadge = require(parent.AvatarExperienceCommon).Components.OfferExpiryBadge

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local IconVariant = Foundation.Enums.IconVariant
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local useTokens = Foundation.Hooks.useTokens

local FFlagAXUpdateOffersEndsUIWithBadge = AvatarExperienceFlags.FFlagAXUpdateOffersEndsUIWithBadge

local function CatalogOffersBannerView(props)
	local tokens = if FFlagAXUpdateOffersEndsUIWithBadge then useTokens() else nil

	return React.createElement(Foundation.View, {
		tag = props.rootTags,
		backgroundStyle = if FFlagAXUpdateOffersEndsUIWithBadge then props.backgroundStyle else nil,
		Size = props.Size,
		Position = props.Position,
		testId = "CatalogOffersBanner",
	}, {
		BannerRow = React.createElement(
			Foundation.View,
			{
				tag = FFlagAXUpdateOffersEndsUIWithBadge
					and "row items-center gap-xsmall size-full-0 auto-y padding-x-medium padding-bottom-small padding-top-xsmall"
					or "row items-center gap-medium size-full-0 auto-y padding-x-medium padding-bottom-small padding-top-xsmall",
				LayoutOrder = 1,
			},
			{
				Leading = if props.offerModalTapAreaEnabled and props.onOfferBannerActivated
					then React.createElement(
						Foundation.View,
						{ tag = "grow auto-y", LayoutOrder = 1, testId = "CatalogOffersBannerDirectApiTapArea" },
						{
							HitTarget = React.createElement("TextButton", {
								Text = "",
								AutoButtonColor = false,
								BackgroundTransparency = 1,
								Size = UDim2.fromScale(1, 1),
								Selectable = false,
								[React.Event.Activated] = props.onOfferBannerActivated,
							}, {
								TapInner = React.createElement(
									Foundation.View,
									{ tag = "row items-center gap-medium size-full-0 auto-y" },
									{
										Icon = if getFoundationIconName(props.iconName)
											then React.createElement(Foundation.Icon, {
												name = getFoundationIconName(props.iconName),
												variant = IconVariant.Filled,
												size = IconSize.Large,
												style = if FFlagAXUpdateOffersEndsUIWithBadge
													then tokens.Color.System.Contrast
													else props.iconEmphasisStyle,
												AnchorPoint = Vector2.new(0.5, 0.5),
												LayoutOrder = 1,
											})
											else nil,

										Title = React.createElement(Foundation.Text, {
											Text = props.titleText,
											RichText = true,
											textStyle = props.titleContentEmphasisStyle,
											tag = "align-y-center grow auto-xy text-title-medium text-wrap text-align-x-left",
											LayoutOrder = 2,
										}),
										ExpiryBadge = if FFlagAXUpdateOffersEndsUIWithBadge and props.expirationTimeInUTC
											then React.createElement(offerExpiryBadge, {
												layoutOrder = 3,
												expirationTimeInUTC = props.expirationTimeInUTC,
											})
											else nil,
									}
								),
							}),
						}
					)
					else React.createElement(
						Foundation.View,
						{ tag = "row items-center grow gap-medium auto-y", LayoutOrder = 1 },
						{
							Icon = if getFoundationIconName(props.iconName)
								then React.createElement(Foundation.Icon, {
									name = getFoundationIconName(props.iconName),
									variant = IconVariant.Regular,
									size = IconSize.Large,
									style = if FFlagAXUpdateOffersEndsUIWithBadge
										then tokens.Color.System.Contrast
										else props.iconEmphasisStyle,
									AnchorPoint = Vector2.new(0.5, 0.5),
									LayoutOrder = 1,
								})
								else nil,

							Title = React.createElement(Foundation.Text, {
								Text = props.titleText,
								RichText = true,
								textStyle = props.titleContentEmphasisStyle,
								tag = "align-y-center grow auto-xy text-title-medium text-wrap text-align-x-left",
								LayoutOrder = 2,
							}),
						}
					),
				Close = React.createElement(
					Foundation.View,
					{ tag = "row items-center auto-xy", LayoutOrder = 2, ZIndex = 2 },
					{
						CloseButton = React.createElement(Foundation.IconButton, {
							icon = IconName.XSmall,
							isCircular = true,
							variant = ButtonVariant.Utility,
							size = InputSize.Small,
							onActivated = props.onCloseActivated,
							testId = "CatalogOffersBannerClose",
						}),
					}
				),
			}
		),
	})
end

return CatalogOffersBannerView