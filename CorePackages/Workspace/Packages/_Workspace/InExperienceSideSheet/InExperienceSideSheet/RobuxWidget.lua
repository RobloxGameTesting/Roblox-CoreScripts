local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local React = require(parent.React)

local Chrome = require(parent.Chrome)
local Foundation = require(parent.Foundation)
local View = Foundation.View

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local RobuxPill = require(parent.RobuxPill).RobuxPill

local AnalyticsConstants = require(InExperienceSideSheet.Analytics.AnalyticsConstants)
local SidesheetAnalytics = require(InExperienceSideSheet.Analytics.SidesheetAnalytics)
local useRobuxBalance = require(InExperienceSideSheet.Hooks.useRobuxBalance)
local GetSideSheetConfigStore = require(InExperienceSideSheet.Stores.GetSideSheetConfigStore)
local registerInGameMenuPeoplePageActions = require(InExperienceSideSheet.Utils.registerInGameMenuPeoplePageActions)
local sideSheetBesideMenuPolicy = require(InExperienceSideSheet.Utils.sideSheetBesideMenuPolicy)
local toggleSideSheet = require(InExperienceSideSheet.Utils.toggleSideSheet)

local FFlagKeepSideSheetOpenBesideMenu = require(InExperienceSideSheet.Flags).FFlagKeepSideSheetOpenBesideMenu
local FFlagSideSheetOpenPeoplePage = require(InExperienceSideSheet.Flags).FFlagSideSheetOpenPeoplePage

local function RobuxWidget(props)
	local robuxBalance = useRobuxBalance()

	local localization = useLocalization({ buyRobux = "IAPExperience.RobuxUpsell.Action.BuyRobux" })

	local v
	if FFlagKeepSideSheetOpenBesideMenu then
		v = { props.onBuyActivated, props.sideSheetOpenBehavior }
	else
		v = { props.onBuyActivated }
	end
	local onBuyActivated = React.useCallback(function()
		local v = FFlagKeepSideSheetOpenBesideMenu
			and not sideSheetBesideMenuPolicy.shouldCloseSideSheetOnItemActivated(props.sideSheetOpenBehavior)
		if v then
			local sideSheetConfigStore = GetSideSheetConfigStore(false)
			if sideSheetConfigStore.getWindowShownBesideSideSheet(false) == "in_experience_shop" then
				registerInGameMenuPeoplePageActions.closeWindowShownBesideSideSheet()
				return
			end
			if props.onBuyActivated() == false then
				return
			end

			if sideSheetConfigStore.getWindowShownBesideSideSheet(false) ~= "in_experience_shop" then
				registerInGameMenuPeoplePageActions.closeWindowShownBesideSideSheet()
				sideSheetConfigStore.setWindowShownBesideSideSheet("in_experience_shop")
			end
			if FFlagSideSheetOpenPeoplePage then
				sideSheetConfigStore.setDidSideSheetOpenWithPeoplePage(false)
			end
			registerInGameMenuPeoplePageActions.closeMenuShownBesideSideSheet()
			return
		end

		props.onBuyActivated()
		toggleSideSheet(false)
		SidesheetAnalytics.logSidesheetClosed(AnalyticsConstants.Source.RobuxWidget)
	end, v)

	local ref = React.useCallback(function(p)
		if p and props.firstIntegrationToFocusCallback then
			props.firstIntegrationToFocusCallback(p)
		end
	end, { props.firstIntegrationToFocusCallback })

	return React.createElement(View, {
		tag = "size-full-0 auto-y padding-bottom-medium",
		LayoutOrder = props.layoutOrder or 1,
	}, {
		RobuxPill = React.createElement(RobuxPill, {
			layoutOrder = 1,
			robuxBalance = robuxBalance,
			buyButtonText = localization.buyRobux,
			onBuyActivated = onBuyActivated,
			isCompact = true,
			ref = ref,
		}),
	})
end

return React.memo(RobuxWidget)