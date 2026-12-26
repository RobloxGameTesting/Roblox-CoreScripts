local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Responsive = require(parent.Responsive)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local tutils = require(parent.tutils)
local SharedFlags = require(parent.SharedFlags)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local BlackbirdUpsellBanner = RobloxSubscriptionPurchaseApp.Components.BlackbirdUpsellBanner
local SurfaceName = RobloxSubscriptionPurchaseApp.SurfaceName
local SurfaceContext = RobloxSubscriptionPurchaseApp.SurfaceContext

local Constants = AvatarExperienceCommon.Constants
local OfferExpiryBadge = AvatarExperienceCommon.Components.OfferExpiryBadge

local CheckoutPageHeader = require(AvatarExperienceCatalog.Components.Checkout.CheckoutPageHeader)
local CheckoutPageBody = require(AvatarExperienceCatalog.Components.Checkout.CheckoutPageBody)
local CheckoutBuyButton = require(AvatarExperienceCatalog.Components.Checkout.CheckoutBuyButton)
local CheckoutTotalLines = require(AvatarExperienceCatalog.Components.Checkout.CheckoutTotalLines)
local CheckoutUnavailableButton = require(AvatarExperienceCatalog.Components.Checkout.CheckoutUnavailableButton)
local CartPricingForOffersTypes = require(AvatarExperienceCatalog.Api.PostCartPricingForOffers.CartPricingForOffersTypes)
local FFlagAXMISWithBlackbird = SharedFlags.FFlagAXMISWithBlackbird
local FFlagEnableSplitPane = SharedFlags.FFlagEnableSplitPane
local FFlagAXEnableExpiredUserLookCheckout = AvatarExperienceFlags.FFlagAXEnableExpiredUserLookCheckout
local FFlagAXMISSmallUIChanges = AvatarExperienceFlags.FFlagAXMISSmallUIChanges
local FFlagAXMISWithOffers = AvatarExperienceFlags.FFlagAXMISWithOffers
local FFlagAXDurables2Option = AvatarExperienceFlags.FFlagAXDurables2Option
local FFlagAXUpdateOffersEndsUIWithBadge = AvatarExperienceFlags.FFlagAXUpdateOffersEndsUIWithBadge
local splitPaneStore = if FFlagEnableSplitPane then require(parent.SplitPane).SplitPaneStore else nil
local useSignalState = if FFlagEnableSplitPane then require(parent.SignalsReact).useSignalState else nil

local function selectDeviceOrientation(p)
	return p.DeviceOrientation
end

local function selectStatusBarHeight(p)
	return if p and p.TopBar and p.TopBar.statusBarHeight then p.TopBar.statusBarHeight else 0
end

local function onActivated()
	RobloxSubscriptionPurchaseApp.initiateRobloxSubscriptionPurchase(
		{ showBackButton = true },
		{
			onFlowComplete = function(_) end,
		},
		nil,
		SurfaceName.CatalogMultiItemCheckoutPage,
		SurfaceContext.InApp,
		nil,
		nil
	)
end

local function CheckoutPage(props)
	local IAPExperience = require(parent.IAPExperience)
	local PurchasePrompt = require(parent.PurchasePrompt)

	local tokens = Foundation.Hooks.useTokens()

	local signalState
	if FFlagEnableSplitPane then
		signalState = useSignalState(splitPaneStore.getStore().getIsBreakpointEnabled)
	else
		signalState = false
	end

	local signalState2
	if FFlagEnableSplitPane then
		signalState2 = useSignalState(splitPaneStore.getStore().getSupportWidthFraction)
	end

	local result = useSelector(selectDeviceOrientation)

	local v = if FFlagEnableSplitPane and signalState then Responsive.Keys.Landscape else result

	local isPortrait = v == Responsive.Keys.Portrait

	local offset = useSelector(selectStatusBarHeight)

	local localization = useLocalization({
		buyLabel = "Feature.Catalog.Action.Buy",
		wearAfterPurchaseLabel = "Feature.Catalog.Checkout.WearAfterPurchase",
		addToMyAvatarsLabel = "Feature.Avatar.Label.Title.AddToMyAvatars",
		addToMyMakeupLooksLabel = "Feature.Avatar.Label.Title.AddToMyMakeupLooks",
		saveOptionsLabel = FFlagAXMISWithOffers and "Feature.Catalog.Label.SaveOptions" or nil,
	})

	local result2 = React.useMemo(function(): boolean
		for _, cartItem in props.cartItems do
			if not Constants.MAKEUP_LOOK_ASSET_TYPES[cartItem.itemSubType] then
				return true
			end
		end
		return false
	end, { props.cartItems })

	local xScale
	if FFlagEnableSplitPane and signalState then
		xScale = signalState2
	else
		xScale = Constants.LANDSCAPE_SCENE_WIDTH_PERCENTAGE
	end

	local xScale2
	if FFlagEnableSplitPane and signalState then
		xScale2 = 1 - signalState2
	else
		xScale2 = Constants.LANDSCAPE_UI_WIDTH_PERCENTAGE
	end

	local udim = if isPortrait then UDim2.fromScale(1, 1) else UDim2.fromScale(xScale, 1)
	local udim_2 = if isPortrait then UDim2.fromScale(0, 0) else UDim2.fromScale(xScale2, 0)

	local children = React.useMemo(function()
		if not FFlagAXMISWithOffers then
			return nil
		end
		local children = {}

		if props.offersAvailable then
			for k, v in props.offersAvailable do
				children["Offer_" .. k] = React.createElement(
					"TextButton",
					{
						Text = "",
						AutomaticSize = Enum.AutomaticSize.XY,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Selectable = false,
						LayoutOrder = 0,
						[React.Event.Activated] = function()
							if props.handleDeselectOfferId then
								props.handleDeselectOfferId(k)
							end
						end,
					},
					{
						Content = if FFlagAXUpdateOffersEndsUIWithBadge
							then React.createElement(Foundation.View, {
								tag = "row gap-medium auto-xy align-y-center",
								Position = UDim2.fromOffset(tokens.Stroke.Standard, 0),
							}, {
								Checkbox = React.createElement(Foundation.Checkbox, {
									label = v.localizedDescription,
									isChecked = v.selected,
									onActivated = function()
										if props.handleDeselectOfferId then
											props.handleDeselectOfferId(k)
										end
									end,
									size = Foundation.Enums.InputSize.Small,
									LayoutOrder = 1,
								}),
								ExpiryBadge = if v.expirationTimeUtc
									then React.createElement(OfferExpiryBadge, {
										layoutOrder = 2,
										expirationTimeInUTC = v.expirationTimeUtc,
									})
									else nil,
							})
							else React.createElement(Foundation.View, {
								tag = "row gap-medium auto-xy align-y-center",
								Position = UDim2.fromOffset(tokens.Stroke.Standard, 0),
							}, {
								Checkbox = React.createElement(Foundation.Checkbox, {
									label = "",
									isChecked = v.selected,
									onActivated = function()
										if props.handleDeselectOfferId then
											props.handleDeselectOfferId(k)
										end
									end,
									size = Foundation.Enums.InputSize.Small,
									LayoutOrder = 1,
								}),
								Label = React.createElement(Foundation.Text, {
									Text = "<b>" .. v.localizedDescription .. "</b>",
									RichText = true,
									tag = "text-body-small content-default auto-xy",
									LayoutOrder = 2,
								}),
							}),
					}
				)
			end
		end

		return children
	end, { props.offersAvailable, props.handleDeselectOfferId })

	if FFlagAXMISWithBlackbird then
		local blackbirdUpsellBannerProductInfo = PurchasePrompt.Utils.getBlackbirdUpsellBannerProductInfo(props.robloxSubscriptionProducts)

		return React.createElement("Frame", {
			BackgroundTransparency = 0,
			BackgroundColor3 = tokens.Color.Surface.Surface_0.Color3,
			BorderSizePixel = 0,
			Transparency = 1,
			[React.Tag] = FFlagEnableSplitPane and "data-testid=CheckoutPage" or nil,
			Size = udim,
			Position = udim_2,
			Active = true,
			Visible = props.isVisible,
			SelectionGroup = true,
			SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
			SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
		}, {
			UIPadding = React.createElement("UIPadding", { PaddingTop = UDim.new(0, offset) }),

			ListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),

			CheckoutPageHeader = React.createElement(Foundation.View, {
				tag = "size-full-0 auto-y",
				isDisabled = not props.isVisible,
				LayoutOrder = 1,
				testId = "CheckoutPageHeaderContainer",
			}, {
				Header = React.createElement(CheckoutPageHeader),
			}),

			CheckoutPageBodyScrollView = React.createElement(
				Foundation.ScrollView,
				{
					LayoutOrder = 2,
					isDisabled = props.isPurchasing,
					scroll = {
						scrollBarVisibility = Foundation.Enums.Visibility.None,
						ScrollingDirection = Enum.ScrollingDirection.Y,
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						CanvasSize = UDim2.fromScale(0, 1),
					},
					flexItem = { FlexMode = Enum.UIFlexMode.Fill },
					Size = UDim2.fromScale(1, 1),
					selection = { Selectable = false },
				},
				{
					ListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					CheckoutPageBody = React.createElement(
						Foundation.View,
						{ tag = "size-full-0 auto-y", LayoutOrder = 1 },
						{
							Body = React.createElement(CheckoutPageBody, {
								cartItems = props.cartItems,
								erroredItemCount = props.erroredItemCount,
							}),
						}
					),
					CheckoutPageBuyOptions = if FFlagAXEnableExpiredUserLookCheckout and props.hideBuyOptions
						then React.createElement(
							Foundation.View,
							{
								tag = FFlagAXDurables2Option
									and "col gap-medium size-full-0 auto-y padding-x-xxlarge padding-bottom-medium"
									or "col gap-medium size-full-0 auto-y padding-x-xxlarge padding-bottom-medium padding-top-xxlarge",
								LayoutOrder = 3,
							},
							{
								OfferCheckboxes = if FFlagAXMISWithOffers and children and #Cryo.Dictionary.keys(children) > 0
									then React.createElement(React.Fragment, nil, children)
									else nil,
							}
						)
						else React.createElement(
							Foundation.View,
							{
								tag = FFlagAXDurables2Option
									and "col gap-medium size-full-0 auto-y padding-x-xxlarge padding-bottom-medium"
									or "col gap-medium size-full-0 auto-y padding-x-xxlarge padding-bottom-medium padding-top-xxlarge",
								LayoutOrder = 3,
							},
							{
								OfferCheckboxes = if FFlagAXMISWithOffers and children and #Cryo.Dictionary.keys(children) > 0
									then React.createElement(React.Fragment, nil, children)
									else nil,

								CheckoutPageWearAfterPurchase = if not FFlagAXMISWithOffers
									then React.createElement(Foundation.Checkbox, {
										label = localization.wearAfterPurchaseLabel,
										size = Foundation.Enums.InputSize.Small,
										isChecked = props.isWearAfterPurchaseChecked,
										onActivated = props.onWearAfterPurchaseToggle,
										isDisabled = props.isPurchasing,
										LayoutOrder = 1,
									})
									else nil,

								AddToMyAvatars = if not FFlagAXMISWithOffers
									then React.createElement(Foundation.Checkbox, {
										label = if result2
											then localization.addToMyAvatarsLabel
											else localization.addToMyMakeupLooksLabel,
										size = Foundation.Enums.InputSize.Small,
										isChecked = props.isAddToMyAvatarsChecked,
										onActivated = props.onAddToMyAvatarsToggle,
										isDisabled = props.isPurchasing,
										LayoutOrder = 2,
									})
									else nil,

								SaveOptions = if FFlagAXMISWithOffers
									then React.createElement(Foundation.View, {
										tag = "row align-y-center auto-xy",
										onActivated = props.onSaveOptionsOpenToggle,
										stateLayer = {
											affordance = Foundation.Enums.StateLayerAffordance.None,
										},
										LayoutOrder = 1,
									}, {
										Label = React.createElement(Foundation.Text, {
											Text = localization.saveOptionsLabel,
											tag = "auto-xy text-body-small",
											LayoutOrder = 1,
										}),
										Chevron = React.createElement(Foundation.Icon, {
											name = if props.isSaveOptionsOpen
												then Foundation.Enums.IconName.ChevronSmallUp
												else Foundation.Enums.IconName.ChevronSmallDown,
											size = Foundation.Enums.IconSize.Medium,
											LayoutOrder = 2,
										}),
									})
									else nil,

								WearAfterPurchaseCheckbox = if FFlagAXMISWithOffers and props.isSaveOptionsOpen
									then React.createElement(Foundation.Checkbox, {
										label = localization.wearAfterPurchaseLabel,
										size = Foundation.Enums.InputSize.Small,
										isChecked = props.isWearAfterPurchaseChecked,
										onActivated = props.onWearAfterPurchaseToggle,
										isDisabled = props.isPurchasing,
										LayoutOrder = 2,
									})
									else nil,

								AddToMyAvatarsCheckbox = if FFlagAXMISWithOffers and props.isSaveOptionsOpen
									then React.createElement(Foundation.Checkbox, {
										label = if result2
											then localization.addToMyAvatarsLabel
											else localization.addToMyMakeupLooksLabel,
										size = Foundation.Enums.InputSize.Small,
										isChecked = props.isAddToMyAvatarsChecked,
										onActivated = props.onAddToMyAvatarsToggle,
										isDisabled = props.isPurchasing,
										LayoutOrder = 3,
									})
									else nil,
							}
						),
				}
			),

			CheckoutPageBuySection = React.createElement(Foundation.View, {
				tag = "col gap-medium size-full-0 auto-y padding-x-xxlarge padding-bottom-xxlarge padding-top-medium",
				LayoutOrder = 4,
				isDisabled = props.isPurchasing,
			}, {
				CheckoutTotalLines = React.createElement(CheckoutTotalLines, {
					itemCount = tutils.fieldCount(props.cartItems),
					totalPrice = props.purchasableItemsTotalPriceInRobux,
					totalOriginalPrice = props.purchasableItemsTotalOriginalPriceInRobux,
					userRobuxBalance = 0,
					LayoutOrder = if FFlagAXMISSmallUIChanges then 2 else 1,
				}),
				DiscountSummary = if props.discountSummaryProps
					then React.createElement(Foundation.View, {
						tag = "size-full-0 auto-y",
						LayoutOrder = if FFlagAXMISSmallUIChanges then 1 else 2,
					}, {
						Content = React.createElement(IAPExperience.DiscountSummary, props.discountSummaryProps),
					})
					else nil,

				CheckoutBuyButton = if props.canPurchase
					then React.createElement(CheckoutBuyButton, {
						onCheckoutButtonActivated = props.onCheckoutButtonActivated,
						isPurchasing = props.isPurchasing,
						label = localization.buyLabel,
						LayoutOrder = 3,
					})
					else React.createElement(CheckoutUnavailableButton, {
						onActivated = props.onUnavailableButtonActivated,
						label = localization.buyLabel,
						LayoutOrder = 3,
					}),
				BlackbirdUpsellBanner = if props.shouldShowBlackbirdUpsellBanner and blackbirdUpsellBannerProductInfo
					then React.createElement(BlackbirdUpsellBanner, {
						productInfo = blackbirdUpsellBannerProductInfo,
						onActivated = onActivated,
						LayoutOrder = 4,
					})
					else nil,
			}),
		})
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 0,
		BackgroundColor3 = tokens.Color.Surface.Surface_0.Color3,
		BorderSizePixel = 0,
		Transparency = 1,
		[React.Tag] = FFlagEnableSplitPane and "data-testid=CheckoutPage" or nil,
		Size = udim,
		Position = udim_2,
		Active = true,
		Visible = props.isVisible,
		SelectionGroup = true,
		SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
		SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
	}, {
		UIPadding = React.createElement("UIPadding", { PaddingTop = UDim.new(0, offset) }),

		ListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		CheckoutPageHeader = React.createElement(Foundation.View, {
			tag = "size-full-0 auto-y",
			isDisabled = not props.isVisible,
			LayoutOrder = 1,
			testId = "CheckoutPageHeaderContainer",
		}, {
			Header = React.createElement(CheckoutPageHeader),
		}),

		CheckoutPageBodyScrollView = React.createElement(
			Foundation.ScrollView,
			{
				LayoutOrder = 2,
				isDisabled = props.isPurchasing,
				scroll = {
					scrollBarVisibility = Foundation.Enums.Visibility.None,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.fromScale(0, 1),
				},
				flexItem = { FlexMode = Enum.UIFlexMode.Fill },
				Size = UDim2.fromScale(1, 1),
				selection = { Selectable = false },
			},
			{
				CheckoutPageBody = React.createElement(CheckoutPageBody, {
					cartItems = props.cartItems,
					erroredItemCount = props.erroredItemCount,
				}),
			}
		),

		CheckoutPageBuyOptions = if FFlagAXEnableExpiredUserLookCheckout and props.hideBuyOptions
			then nil
			else React.createElement(
				Foundation.View,
				{ tag = "size-full-0 auto-y col gap-medium padding-x-xxlarge padding-y-medium", LayoutOrder = 3 },
				{
					CheckoutPageWearAfterPurchase = React.createElement(Foundation.Checkbox, {
						label = localization.wearAfterPurchaseLabel,
						size = Foundation.Enums.InputSize.Small,
						isChecked = props.isWearAfterPurchaseChecked,
						onActivated = props.onWearAfterPurchaseToggle,
						isDisabled = props.isPurchasing,
						LayoutOrder = 1,
					}),
					AddToMyAvatars = React.createElement(Foundation.Checkbox, {
						label =
							if result2 then localization.addToMyAvatarsLabel else localization.addToMyMakeupLooksLabel,
						size = Foundation.Enums.InputSize.Small,
						isChecked = props.isAddToMyAvatarsChecked,
						onActivated = props.onAddToMyAvatarsToggle,
						isDisabled = props.isPurchasing,
						LayoutOrder = 2,
					}),
				}
			),

		CheckoutPageBuyBorder = React.createElement(Foundation.View, {
			Size = UDim2.new(1, 0, 0, 1),
			backgroundStyle = tokens.Color.Stroke.Muted,
			LayoutOrder = 4,
		}),

		CheckoutPageBuySection = React.createElement(Foundation.View, {
			tag = "size-full-0 auto-y col gap-medium padding-xxlarge",
			LayoutOrder = 5,
			isDisabled = props.isPurchasing,
		}, {
			CheckoutTotalLines = React.createElement(CheckoutTotalLines, {
				itemCount = tutils.fieldCount(props.cartItems),
				totalPrice = props.purchasableItemsTotalPriceInRobux,
				totalOriginalPrice = props.purchasableItemsTotalOriginalPriceInRobux,
				userRobuxBalance = 0,
			}),
			CheckoutBuyButton = if props.canPurchase
				then React.createElement(CheckoutBuyButton, {
					onCheckoutButtonActivated = props.onCheckoutButtonActivated,
					isPurchasing = props.isPurchasing,
					label = localization.buyLabel,
				})
				else React.createElement(CheckoutUnavailableButton, {
					onActivated = props.onUnavailableButtonActivated,
					label = localization.buyLabel,
				}),
		}),
	})
end

return React.memo(CheckoutPage, tutils.deepEqual)