local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalization = require(parent.Localization).Hooks.useLocalization
local AppPage = require(parent.RobloxAppEnums).AppPage
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local Foundation = require(parent.Foundation)
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local ButtonSize = Foundation.Enums.ButtonSize
local InputSize = Foundation.Enums.InputSize
local FlyoutAnalytics = require(script.Parent.Parent.Analytics.FlyoutAnalytics)
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local FlyoutContentSettings = require(script.Parent.Parent.Config.FlyoutContentSettings)

local SharedFlags = require(parent.SharedFlags)
local FFlagCTAChangeMorePageFlyoutButtonText = SharedFlags.FFlagCTAChangeMorePageFlyoutButtonText
local FFlagFlyoutMediumBottomActionButtons = SharedFlags.FFlagFlyoutMediumBottomActionButtons

local function FlyoutQuickSigninButton(props)
	local dispatch = useDispatch()
	local roactService = useRoactService(AppEventIngestService)

	local onActivated = React.useCallback(function()
		props.closeDrawer()
		local v = { name = AppPage.CrossDeviceLogin }
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(navigateDown(v))
		end
		local quickSignin = FlyoutContentSettings.ItemType.QuickSignin
		FlyoutAnalytics.sendMoreLegacyAndFlyoutItemClickEvent(roactService, quickSignin)
	end, { roactService, props.closeDrawer })

	local localization = useLocalization({
		title = FFlagCTAChangeMorePageFlyoutButtonText and "Authentication.Login.Action.QuickSignIn"
			or "Authentication.CrossDevice.Heading.QuickLogin",
	})

	return React.createElement(Button, {
		testId = "--core-ui-flyout-button-quick-signin",
		text = localization.title,
		variant = ButtonVariant.Standard,
		LayoutOrder = props.layoutOrder,
		onActivated = onActivated,
		isDisabled = false,
		size = if FFlagFlyoutMediumBottomActionButtons then InputSize.Medium else ButtonSize.Large,
		width = UDim.new(1, 0),
	})
end

return FlyoutQuickSigninButton