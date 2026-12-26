local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)

local Service = require(Chrome.Service)
local Constants = require(Chrome.ChromeShared.Unibar.Constants)
local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local InExperienceShop = require(CorePackages.Workspace.Packages.InExperienceShop)
local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)
local FFlagEnableSideSheetRobuxWidget = require(Chrome.Flags.FFlagEnableSideSheetRobuxWidget)
local FFlagLogFreeTrialDotAndMenuItemClick = require(Chrome.Flags.FFlagLogFreeTrialDotAndMenuItemClick)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagHideHeaderForBuyRobuxInExperienceShop = SharedFlags.FFlagHideHeaderForBuyRobuxInExperienceShop
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu

local SideSheetOpenBehavior = Chrome2.Enums.SideSheetOpenBehavior

local function isShopWindowOpen(): boolean -- 2 equivalent calls inferred from this helper
	return Service:integrations()[Constants.IN_EXPERIENCE_SHOP_ID] ~= nil
		and Service:isWindowOpen(Constants.IN_EXPERIENCE_SHOP_ID) == true
end

local function openShop()
	if Service:isIntegrationValid(Constants.IN_EXPERIENCE_SHOP_ID) or FFlagHideHeaderForBuyRobuxInExperienceShop then
		if FFlagHideHeaderForBuyRobuxInExperienceShop then
			InExperienceShop.setOpenedFromBuyRobux(true)
		end

		local windowOpen
		if FFlagKeepSideSheetOpenBesideMenu then
			windowOpen = isShopWindowOpen() -- inferred equivalent call
		else
			windowOpen = Service:isWindowOpen(Constants.IN_EXPERIENCE_SHOP_ID)
		end
		if not windowOpen then
			InExperienceShop.requestOpenToRobuxTab()
		end
		if FFlagLogFreeTrialDotAndMenuItemClick then
			require(Chrome.Integrations.InExperienceShop.trialIndicatorShopOpen).beginOutsideTrialIndicator()
		end
		Service:activate(Constants.IN_EXPERIENCE_SHOP_ID)
		if FFlagLogFreeTrialDotAndMenuItemClick then
			require(Chrome.Integrations.InExperienceShop.trialIndicatorShopOpen).finishOutsideTrialIndicator()
		end
		if FFlagKeepSideSheetOpenBesideMenu then
			return isShopWindowOpen() -- inferred equivalent call
		end

		return nil
	end
	return if FFlagKeepSideSheetOpenBesideMenu then false else nil
end

local function RobuxWidgetIntegration(props)
	return React.createElement(InExperienceSideSheet.RobuxWidget, {
		layoutOrder = props.layoutOrder,
		placement = props.placement,
		sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then props.sideSheetOpenBehavior else nil,
		onBuyActivated = openShop,
		firstIntegrationToFocusCallback = props.firstIntegrationToFocusCallback,
	})
end

local result
if FFlagEnableSideSheetRobuxWidget and isSideSheetEnabled then
	result = Service:register({
		id = "RobuxWidget",
		label = "Feature.Catalog.Label.BuyRobux",
		activated = function() end,
		initialAvailability = Service.AvailabilitySignal.Available,
		sideSheetPlacement = Chrome2.Enums.SideSheetPlacement.ScrollableContentTop,
		sideSheetOpenBehavior =
			if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.WindowBesideSheet else nil,

		components = { Widget = RobuxWidgetIntegration },
	})
end

return result or {}