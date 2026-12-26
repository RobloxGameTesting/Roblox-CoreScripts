local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useLocalRobuxBalance = require(parent.RobloxAppHooks).useLocalRobuxBalance
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Divider = Foundation.Divider
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow
local ReactUtils = require(parent.ReactUtils)
local createNextOrder = ReactUtils.createNextOrder
local Constants = require(script.Parent.Parent.Constants)
local useFlyoutNavigationItems = require(script.Parent.Parent.Hooks.useFlyoutNavigationItems)
local DrawerContainer = require(parent.Drawer).DrawerContainer
local useDeviceInsets = require(parent.Responsive).useDeviceInsets
local RobuxPill = require(script.Parent.RobuxPill)
local FlyoutNavigationList = require(script.Parent.FlyoutNavigationList)
local FlyoutQuickSigninButton = require(script.Parent.FlyoutQuickSigninButton)
local FlyoutReportLogs = require(script.Parent.FlyoutReportLogs)
local FlyoutSwitchAccountButton = require(script.Parent.FlyoutSwitchAccountButton)
local FlyoutProfileCard = require(script.Parent.FlyoutProfileCard)
local SwitchAccountTooltip = require(script.Parent.SwitchAccountTooltip)
local useFlyoutSwitchAccount = require(script.Parent.Parent.Hooks.useFlyoutSwitchAccount)
local useDismissFlyoutOnPartyTopBanner = require(script.Parent.Parent.Hooks.useDismissFlyoutOnPartyTopBanner)
local useSetDrawerVisible = require(parent.Drawer).Hooks.useSetDrawerVisible

local FFlagFlyoutSidePanelUseSharedProfileCard = require(script.Parent.Parent.Flags.FFlagFlyoutSidePanelUseSharedProfileCard)

local profileCard = if FFlagFlyoutSidePanelUseSharedProfileCard then require(parent.ProfileCard).ProfileCard else nil

local useFlyoutSidePanelLogging = require(script.Parent.Parent.Hooks.useFlyoutSidePanelLogging)
local FlyoutAccountSwitcherIXP = require(parent.SharedExperimentDefinition).FlyoutAccountSwitcherIXP
local FlyoutAnalytics = require(script.Parent.Parent.Analytics.FlyoutAnalytics)

local TermsPrivacyFooter = require(script.Parent.TermsPrivacyFooter)

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableBlackbird = SharedFlags.FFlagEnableBlackbird
local FFlagEnableBlackbirdOnFlyoutMenu = SharedFlags.FFlagEnableBlackbirdOnFlyoutMenu
local defineFastFlag = game:DefineFastFlag("EnableBlackbirdUpsellOnFlyoutMenu", false)
local FFlagEnableFlyoutMenuRobuxCardRefactor = SharedFlags.FFlagEnableFlyoutMenuRobuxCardRefactor
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck
local FFlagEnablePlusReferralFlyoutEntry = SharedFlags.FFlagEnablePlusReferralFlyoutEntry
local FFlagEnablePlusReferralRecipientFlyoutEntry = SharedFlags.FFlagEnablePlusReferralRecipientFlyoutEntry
local FFlagFixOverlayTopInsetForDeviceSafeInsets = SharedFlags.FFlagFixOverlayTopInsetForDeviceSafeInsets
local shouldUseDeviceSafeInsets = require(parent.Display).shouldUseDeviceSafeInsets
local FFlagFlyoutSidePanelUseProfileFrameThumbnail = SharedFlags.FFlagFlyoutSidePanelUseProfileFrameThumbnail

local useHasRobloxSubscription =
	if FFlagEnableBlackbirdCheck then require(script.Parent.Parent.Hooks.useHasRobloxSubscription) else nil

local usePlusReferralFlyoutBannerBlindness = if FFlagEnablePlusReferralFlyoutEntry or FFlagEnablePlusReferralRecipientFlyoutEntry
	then require(script.Parent.Parent.Hooks.usePlusReferralFlyoutBannerBlindness)
	else nil

local defineFastInt = game:DefineFastInt("PlusReferralRecipientFlyoutBannerMaxImpressions", 10)

local PlusReferralBanner = if FFlagEnablePlusReferralFlyoutEntry then require(script.Parent.PlusReferralBanner) else nil

local PlusReferralRecipientBanner =
	if FFlagEnablePlusReferralRecipientFlyoutEntry then require(script.Parent.PlusReferralRecipientBanner) else nil

local BlackbirdUpsellBanner = if FFlagEnableBlackbird and FFlagEnableBlackbirdOnFlyoutMenu and defineFastFlag
	then require(script.Parent.BlackbirdUpsellBanner)
	else nil

local function selectStatusBarHeight(p)
	return p.TopBar.statusBarHeight or 0
end

local function selectGlobalGuiInset(p)
	return p.GlobalGuiInset or { left = 0, top = 0, right = 0, bottom = 0 }
end

local function getFlyoutMenuWidth(x: number, scale: number): number -- 1 equivalent call inferred from this helper
	local difference = x - Constants.FLYOUT_SIDE_PADDING * scale
	return math.min(Constants.FLYOUT_SIDE_PANEL_WIDTH * scale, difference)
end

local function fn(props, _)
	local tokens = useTokens()
	local robuxBalance = useLocalRobuxBalance()
	local result = useSelector(selectStatusBarHeight)
	local result2 = useSelector(selectGlobalGuiInset)
	local deviceSafeInsets
	if FFlagFixOverlayTopInsetForDeviceSafeInsets then
		local deviceInsets = useDeviceInsets()
		deviceSafeInsets = if shouldUseDeviceSafeInsets then deviceInsets else nil
	end
	local topOffset = result2.top + result
	local bottom = if deviceSafeInsets then 0 else result2.bottom
	local screenSize = useScreenSize()
	local flyoutMenuWidth = getFlyoutMenuWidth(screenSize.X, tokens.Config.UI.Scale) -- inferred equivalent call

	local appPolicy = useAppPolicy(function(p)
		return p.getDisableBlackbirdEntrypoints() or false
	end)
	local hasRobloxSubscription = if FFlagEnableBlackbirdCheck then useHasRobloxSubscription() else false
	local v = false
	local isLoading = false
	local referrerId

	if FFlagEnablePlusReferralRecipientFlyoutEntry then
		local pendingReferral = props.pendingReferral
		local recipientEligibility = props.recipientEligibility
		local hasPending = if pendingReferral then pendingReferral.hasPending else false
		referrerId = if pendingReferral then pendingReferral.referrerId else nil
		local eligible = if recipientEligibility then recipientEligibility.eligible else false
		local plusReferralFlyoutBannerBlindness = usePlusReferralFlyoutBannerBlindness(
			not hasRobloxSubscription and hasPending and eligible,
			"RobloxPlusUpsellImpressionCount4",
			defineFastInt
		)
		v = not appPolicy
			and FFlagEnableBlackbird
			and not hasRobloxSubscription
			and hasPending
			and eligible
			and plusReferralFlyoutBannerBlindness

		local isLoading2 = if recipientEligibility then recipientEligibility.isLoading else false
		if pendingReferral then
			isLoading = pendingReferral.isLoading or hasPending and isLoading2
		else
			isLoading = false
		end
	end
	local flag = not appPolicy
		and BlackbirdUpsellBanner ~= nil
		and not hasRobloxSubscription
		and not v
		and not isLoading
	local v2 = false

	if FFlagEnablePlusReferralFlyoutEntry then
		local senderEligibility = props.senderEligibility
		local eligible = if senderEligibility then senderEligibility.eligible else false
		local plusReferralFlyoutBannerBlindness = usePlusReferralFlyoutBannerBlindness(
			hasRobloxSubscription and eligible,
			"RobloxPlusUpsellImpressionCount2"
		)
		v2 = hasRobloxSubscription and eligible and plusReferralFlyoutBannerBlindness
	end

	local v3 = robuxBalance and robuxBalance >= 0
	local v4 = v3 or flag or v2 or v
	local flyoutNavigationItems = useFlyoutNavigationItems()
	local nextOrder = createNextOrder()
	local setDrawerVisible = useSetDrawerVisible()

	local roactService
	if FFlagFlyoutSidePanelUseSharedProfileCard then
		roactService = useRoactService(AppEventIngestService)
	end
	useFlyoutSidePanelLogging(flyoutNavigationItems.myLibraryItems)

	local closeDrawer = React.useCallback(function()
		setDrawerVisible(false)
	end, { setDrawerVisible })

	local flyoutSwitchAccount
	if FlyoutAccountSwitcherIXP.isUsernameAccountSwitcherEnabled() then
		flyoutSwitchAccount = useFlyoutSwitchAccount(props.onSwitchAccountActivated, closeDrawer)
	end

	local onDrawerClosedAnalytics = React.useCallback(function(p)
		FlyoutAnalytics.onFlyoutSidePanelClosed(p)
	end, {})

	local onProfileActivated
	if FFlagFlyoutSidePanelUseSharedProfileCard then
		onProfileActivated = React.useCallback(function()
			closeDrawer()
			if props.onProfileActivated then
				props.onProfileActivated()
				local id = props.localUserModel and props.localUserModel.id or ""
				FlyoutAnalytics.sendMoreLegacyAndFlyoutItemClickEvent(roactService, "Profile", id)
			end
		end, { closeDrawer, roactService, props.localUserModel, props.onProfileActivated })
	end

	local children = React.createElement(React.Fragment, nil, {
		UIPadding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, tokens.Padding.XLarge),
			PaddingBottom = UDim.new(0, tokens.Padding.XLarge),
			PaddingLeft = UDim.new(0, tokens.Padding.XLarge),
			PaddingRight = UDim.new(0, tokens.Padding.XLarge),
		}),
		UIListLayout = React.createElement("UIListLayout", {
			Padding = UDim.new(0, tokens.Gap.Large),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
		}),
		ProfileCard = if FFlagFlyoutSidePanelUseSharedProfileCard
			then React.createElement(profileCard, {
				layoutOrder = nextOrder(),
				localUserModel = props.localUserModel,
				isRobloxSubscriber = if FFlagEnableBlackbirdCheck then hasRobloxSubscription else nil,
				onProfileActivated = onProfileActivated,
				onSwitchAccountActivated = if FlyoutAccountSwitcherIXP.isUsernameAccountSwitcherEnabled()
					then flyoutSwitchAccount.onProfileActivated
					else nil,

				switchAccountAnchorRef = if FlyoutAccountSwitcherIXP.isUsernameAccountSwitcherEnabled()
					then flyoutSwitchAccount.anchorRef
					else nil,

				useProfileFrameThumbnail = FFlagFlyoutSidePanelUseProfileFrameThumbnail,
			})
			else React.createElement(FlyoutProfileCard, {
				layoutOrder = nextOrder(),
				localUserModel = props.localUserModel,
				isRobloxSubscriber = if FFlagEnableBlackbirdCheck then hasRobloxSubscription else nil,
				onProfileActivated = props.onProfileActivated,
				closeDrawer = closeDrawer,
			}),
		SwitchAccountTooltip = if FlyoutAccountSwitcherIXP.isSwitchAccountTooltipEnabled()
			then React.createElement(SwitchAccountTooltip, {
				anchorRef = flyoutSwitchAccount.anchorRef,
				isEligible = props.onSwitchAccountActivated ~= nil,
				dismissRef = flyoutSwitchAccount.dismissRef,
			})
			else nil,

		RobuxPill = if not FFlagEnableFlyoutMenuRobuxCardRefactor and v3
			then React.createElement(RobuxPill, {
				layoutOrder = nextOrder(),
				openPurchaseRobuxPage = props.openPurchaseRobuxPage,
				robuxBalance = robuxBalance,
				closeDrawer = closeDrawer,
			})
			else nil,

		RobuxCard = if FFlagEnableFlyoutMenuRobuxCardRefactor and v4
			then React.createElement(Foundation.View, {
				tag = "col size-full-0 auto-y",
				LayoutOrder = nextOrder(),
				stroke = {
					Color = tokens.Color.Stroke.Default.Color3,
					Transparency = tokens.Color.Stroke.Default.Transparency,
					Thickness = tokens.Stroke.Standard,
				},
				cornerRadius = UDim.new(0, tokens.Radius.Medium),
			}, {
				RobuxPill = if v3
					then React.createElement(RobuxPill, {
						layoutOrder = 1,
						openPurchaseRobuxPage = props.openPurchaseRobuxPage,
						robuxBalance = robuxBalance,
						closeDrawer = closeDrawer,
					})
					else nil,

				UpsellDivider = if v3 and flag then React.createElement(Divider, { LayoutOrder = 2 }) else nil,

				BlackbirdUpsellBanner = if flag
					then React.createElement(BlackbirdUpsellBanner, {
						layoutOrder = 3,
						closeDrawer = closeDrawer,
					})
					else nil,

				PlusReferralDivider =
					if v2 and (v3 or flag) then React.createElement(Divider, { LayoutOrder = 4 }) else nil,

				PlusReferralBanner = if v2
					then React.createElement(PlusReferralBanner, {
						layoutOrder = 5,
						closeDrawer = closeDrawer,
					})
					else nil,

				PlusReferralRecipientDivider =
					if v and (v3 or flag or v2) then React.createElement(Divider, { LayoutOrder = 6 }) else nil,

				PlusReferralRecipientBanner = if v
					then React.createElement(PlusReferralRecipientBanner, {
						layoutOrder = 7,
						closeDrawer = closeDrawer,
						referrerId = referrerId,
						onOpenReferralSheet = props.onOpenReferralSheet,
					})
					else nil,
			})
			else nil,

		MyLibrary = React.createElement(FlyoutNavigationList, {
			layoutOrder = nextOrder(),
			navigationItems = flyoutNavigationItems.myLibraryItems,
			closeDrawer = closeDrawer,
			buildCreatorWebNavUrl = props.buildCreatorWebNavUrl,
		}),
		Divider = React.createElement(Divider, {
			testId = FFlagLuaAppAddTestIdsForArrow and "--core-ui-flyout-divider-library" or nil,
			LayoutOrder = nextOrder(),
		}),
		AdditionalNavigation = React.createElement(FlyoutNavigationList, {
			layoutOrder = nextOrder(),
			navigationItems = flyoutNavigationItems.additionalNavigationItems,
			closeDrawer = closeDrawer,
			buildCreatorWebNavUrl = props.buildCreatorWebNavUrl,
		}),
		SwitchAccountButton = if props.onSwitchAccountActivated and FlyoutAccountSwitcherIXP.isBottomButtonEnabled()
			then React.createElement(FlyoutSwitchAccountButton, {
				layoutOrder = nextOrder(),
				onSwitchAccountActivated = if FlyoutAccountSwitcherIXP.isUsernameAccountSwitcherEnabled()
					then flyoutSwitchAccount.onBottomButtonActivated
					else props.onSwitchAccountActivated,
				closeDrawer = if FlyoutAccountSwitcherIXP.isUsernameAccountSwitcherEnabled() then nil else closeDrawer,
			})
			else nil,

		QuickSigninButton = React.createElement(FlyoutQuickSigninButton, {
			layoutOrder = nextOrder(),
			closeDrawer = closeDrawer,
		}),
		LogOut = props.renderLogOut(nextOrder()),
		ReportLogs = if props.openReportLogConfirmation
			then React.createElement(FlyoutReportLogs, {
				layoutOrder = nextOrder(),
				openReportLogConfirmation = props.openReportLogConfirmation,
				closeDrawer = closeDrawer,
			})
			else nil,

		TermsPrivacyFooter = React.createElement(TermsPrivacyFooter, {
			layoutOrder = nextOrder(),
			closeDrawer = closeDrawer,
		}),
	})
	useDismissFlyoutOnPartyTopBanner()
	return React.createElement(DrawerContainer, {
		displayOrder = props.displayOrder,
		menuWidth = flyoutMenuWidth,
		children = children,
		topOffset = topOffset,
		bottomOffset = bottom,
		deviceSafeInsets = deviceSafeInsets,
		backgroundStyle = tokens.Color.Surface.Surface_0,
		onDrawerClosedAnalytics = onDrawerClosedAnalytics,
	})
end

return React.memo(fn)