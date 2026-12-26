local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UnifiedPurchaseCompletionModal = require(parent.IAPExperience).UnifiedPurchaseCompletionModal
local FFlagShopRobuxPurchaseCompletionModal = require(InExperienceShop.Flags.FFlagShopRobuxPurchaseCompletionModal)
local View = Foundation.View
local Tabs = Foundation.Tabs
local FillBehavior = Foundation.Enums.FillBehavior
local useTokens = Foundation.Hooks.useTokens

local SharedFlags = require(parent.SharedFlags)
local isSubjectToDesktopPolicies = SharedFlags.isSubjectToDesktopPolicies
local FFlagHideHeaderForBuyRobuxInExperienceShop = SharedFlags.FFlagHideHeaderForBuyRobuxInExperienceShop

local TopBar = require(InExperienceShop.Components.TopBar)
local ShopAbuseReportOverlay = if SharedFlags.FFlagEnableReportingFlowForExperienceShop
	then require(InExperienceShop.Components.ShopAbuseReportOverlay)
	else nil

local SearchInputContainer = require(InExperienceShop.Components.SearchInput.SearchInputContainer)
local OfferDetailsDialog = require(InExperienceShop.Components.OfferDialogs.OfferDetailsDialog)
local OfferTermsDialog = require(InExperienceShop.Components.OfferDialogs.OfferTermsDialog)

local TrialRedemptionErrorDialogContainer = require(InExperienceShop.Components.TrialRedemptionErrorDialog.TrialRedemptionErrorDialogContainer)
local ShopHomePageContainer = require(InExperienceShop.Components.ShopHomePage.ShopHomePageContainer)
local CategoryPageContainer = require(InExperienceShop.Components.CategoryPage.CategoryPageContainer)
local SearchResultsContainer = require(InExperienceShop.Components.SearchResultsPage.SearchResultsContainer)
local ItemDetailsContainer = require(InExperienceShop.Components.ItemDetails.ItemDetailsContainer)
local CreatorEarlyAccessBanner = require(InExperienceShop.Components.CreatorEarlyAccessBanner)
local DesktopOfferBanner = require(InExperienceShop.Components.DesktopOfferBanner)
local Types = require(InExperienceShop.Types)
local findSection = require(InExperienceShop.Utils.findSection)
local OfferDialogState = require(InExperienceShop.Components.OfferDialogs.OfferDialogState)
local useShopOfferChip = require(InExperienceShop.Hooks.useShopOfferChip)

local FFlagEnableCreatorEarlyAccessBannerInShop = require(InExperienceShop.Flags.FFlagEnableCreatorEarlyAccessBannerInShop)
local FFlagShopBlockClickPassThrough = require(InExperienceShop.Flags.FFlagShopBlockClickPassThrough)
local FFlagShowLargerOfferBannerOnDesktop2 = require(InExperienceShop.Flags.FFlagShowLargerOfferBannerOnDesktop2)
local FFlagLuaAppEnableGamePassFreeTrials = require(InExperienceShop.Flags.FFlagLuaAppEnableGamePassFreeTrials)
local useShopReportOverflow = require(InExperienceShop.Hooks.useShopReportOverflow)

local function ShopView(props)
	local isSearchOpen = props.isSearchOpen
	local v = not isSearchOpen and #props.tabs > 0
	if FFlagHideHeaderForBuyRobuxInExperienceShop then
		v = v and not props.hideTabs
	end
	local selectedItem = props.selectedItem

	local isHome = props.selectedCategoryId == "home" or findSection(props.sections, props.selectedCategoryId) == nil

	local offerModal = props.offer.offerModal
	local subjectToDesktopPolicies = FFlagShowLargerOfferBannerOnDesktop2 and isSubjectToDesktopPolicies()

	local v2 = subjectToDesktopPolicies
		and not isSearchOpen
		and isHome
		and props.offer.showOfferChip
		and offerModal ~= nil

	local topRow = React.createElement(
		View,
		{ tag = "row align-y-center size-full-1200", LayoutOrder = 1 },
		{
			Search = if isSearchOpen
				then React.createElement(SearchInputContainer, {
					text = props.searchQuery,
					onTextChanged = props.onSearchQueryChanged,
					onSearchSubmit = props.onSearchSubmit,
					onBack = props.onSearchCancel,
				})
				else nil,

			TopBar = if not isSearchOpen
				then React.createElement(TopBar, {
					onClose = props.onClose,
					onSearchOpen = props.onSearchOpen,
					isReportingEnabled = props.isReportingEnabled,
					isContentPersonalizationEnabled = props.isContentPersonalizationEnabled,
					isOverflowMenuOpen = props.isOverflowMenuOpen,
					onOverflowActivated = props.onOverflowActivated,
					onOverflowMenuClosed = props.onOverflowMenuClosed,
					onMenuItemActivated = props.onMenuItemActivated,
					showOfferChip = props.offer.showOfferChip and not subjectToDesktopPolicies,
					offerChipText = props.offer.offerChipText,
					offerChipIcon = props.offer.offerChipIcon,
					onOfferChipActivated = props.offer.onOfferChipActivated,
				})
				else nil,
		}
	)

	local offerBanner

	if v2 and offerModal ~= nil then
		offerBanner = React.createElement(
			View,
			{ tag = "size-full-0 auto-y padding-x-xlarge padding-top-medium", LayoutOrder = 4 },
			{
				Banner = React.createElement(DesktopOfferBanner, {
					text = props.offer.offerBodyText,
					icon = props.offer.offerChipIcon,
					link = if offerModal.termsAndConditions ~= nil
						then { text = props.offer.offerViewTermsText, onActivated = props.offer.onOfferViewTerms }
						else nil,
					testId = "DesktopOfferBanner",
				}),
			}
		)
	end

	local fFlagShopBlockClickPassThrough = FFlagShopBlockClickPassThrough()

	local tokens = if fFlagShopBlockClickPassThrough then useTokens() else nil

	return React.createElement(View, {
		tag = {
			["data-testid=ShopView"] = true,
			["size-full"] = true,
			["padding-x-large padding-top-medium"] = props.fullScreen,
		},
	}, {
		Content = React.createElement(
			fFlagShopBlockClickPassThrough and "Frame" or View,
			if fFlagShopBlockClickPassThrough then {
				Active = true,
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = props.overMediaColor,
				BackgroundTransparency = props.overMediaTransparency,
				ClipsDescendants = true,
			} else {
				tag = "size-full radius-medium clip",
				backgroundStyle = {
					Color3 = props.overMediaColor,
					Transparency = props.overMediaTransparency,
				},
			},
			{
				Corner = if fFlagShopBlockClickPassThrough
					then React.createElement("UICorner", {
						CornerRadius = UDim.new(0, tokens.Radius.Medium),
					})
					else nil,

				ShopLayer = React.createElement(View, {
					tag = "col size-full",
					Visible = selectedItem == nil,
				}, {
					TopRow = topRow,
					EarlyAccessBanner = if FFlagEnableCreatorEarlyAccessBannerInShop() and not isSearchOpen
						then React.createElement(
							View,
							{ tag = "size-full-0 auto-y padding-x-xlarge", LayoutOrder = 2 },
							{
								Banner = React.createElement(CreatorEarlyAccessBanner),
							}
						)
						else nil,

					Categories = if v
						then React.createElement(
							View,
							{
								tag = "size-full-0 auto-y padding-x-xlarge",
								LayoutOrder = 3,
							},
							{
								Tabs = React.createElement(Tabs, {
									activeTabId = props.selectedCategoryId,
									onActivated = props.onCategorySelected,
									fillBehavior = FillBehavior.Fit,
									tabs = props.tabs,
								}),
							}
						)
						else nil,

					OfferBanner = offerBanner,
					PageSlot = React.createElement(View, {
						tag = "col fill size-full-0 padding-top-medium",
						LayoutOrder = if FFlagShowLargerOfferBannerOnDesktop2 then 5 else 4,
						onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
					}, {
						Search = if isSearchOpen
							then React.createElement(SearchResultsContainer, {
								sections = props.sections,
								committedQuery = props.committedQuery,
								itemsPerRow = props.itemsPerRow,
								onItemActivated = props.onItemActivated,
							})
							else nil,

						Home = if not isSearchOpen
							then React.createElement(ShopHomePageContainer, {
								sections = props.sections,
								itemsPerRow = props.itemsPerRow,
								onCategoryActivated = props.onCategorySelected,
								onItemActivated = props.onItemActivated,
								Visible = isHome,
							})
							else nil,

						Category = if not isSearchOpen and not isHome
							then React.createElement(CategoryPageContainer, {
								sections = props.sections,
								sectionId = props.selectedCategoryId,
								itemsPerRow = props.itemsPerRow,
								onItemActivated = props.onItemActivated,
							})
							else nil,
					}),
				}),

				Details = if selectedItem ~= nil
					then React.createElement(ItemDetailsContainer, {
						item = selectedItem,
						disableBuy = props.selectedItemDisableBuy,
						onClose = props.onDetailsClose,
					})
					else nil,
			}
		),

		RobuxPurchaseSuccess = if FFlagShopRobuxPurchaseCompletionModal and props.robuxPurchaseSuccess ~= nil
			then React.createElement(UnifiedPurchaseCompletionModal, {
				bodyText = props.robuxPurchaseSuccess.bodyText,
				buttons = {
					onActivated = props.robuxPurchaseSuccess.onClose,
					onClose = props.robuxPurchaseSuccess.onClose,
				},
			})
			else nil,

		ReportOverlay = if props.topBarReportSession and ShopAbuseReportOverlay
			then React.createElement(ShopAbuseReportOverlay, {
				abuseVector = props.topBarReportSession.abuseVector,
				targetId = props.topBarReportSession.targetId,
				onClose = props.onTopBarReportClose,
			})
			else nil,

		OfferDetails = if props.offer.offerDialog == OfferDialogState.Details and props.offer.offerModal ~= nil
			then React.createElement(OfferDetailsDialog, {
				modal = props.offer.offerModal,
				expirationTimeInUTC = props.offer.offerExpirationTimeInUTC,
				onShopNow = props.offer.onOfferShopNow,
				onViewTerms = props.offer.onOfferViewTerms,
				onClose = props.offer.onOfferDetailsClose,
			})
			else nil,

		OfferTerms = if props.offer.offerDialog == OfferDialogState.Terms and props.offer.offerModal ~= nil and props.offer.offerModal.termsAndConditions ~= nil
			then React.createElement(OfferTermsDialog, {
				terms = props.offer.offerModal.termsAndConditions,
				onClose = props.offer.onOfferTermsClose,
			})
			else nil,

		TrialRedemptionError = if FFlagLuaAppEnableGamePassFreeTrials
			then React.createElement(TrialRedemptionErrorDialogContainer)
			else nil,
	})
end

return ShopView