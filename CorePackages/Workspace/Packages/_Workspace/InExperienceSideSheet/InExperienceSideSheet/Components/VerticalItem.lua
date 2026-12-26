local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local parent = InExperienceSideSheet.Parent
local Chrome = require(parent.Chrome)
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local Text = Foundation.Text

local AnalyticsConstants = require(InExperienceSideSheet.Analytics.AnalyticsConstants)
local SidesheetAnalytics = require(InExperienceSideSheet.Analytics.SidesheetAnalytics)

local Constants = require(InExperienceSideSheet.Common.Constants)
local GetSideSheetConfigStore = require(InExperienceSideSheet.Stores.GetSideSheetConfigStore)
local closePeoplePageOpenedWithSideSheet = require(InExperienceSideSheet.Utils.closePeoplePageOpenedWithSideSheet)
local registerInGameMenuPeoplePageActions = require(InExperienceSideSheet.Utils.registerInGameMenuPeoplePageActions)
local sideSheetBesideMenuPolicy = require(InExperienceSideSheet.Utils.sideSheetBesideMenuPolicy)
local toggleSideSheet = require(InExperienceSideSheet.Utils.toggleSideSheet)

local Flags = require(InExperienceSideSheet.Flags)
local FFlagKeepSideSheetOpenBesideMenu = Flags.FFlagKeepSideSheetOpenBesideMenu
local FFlagSideSheetOpenPeoplePage = Flags.FFlagSideSheetOpenPeoplePage

local function isIntegrationShownBesideSideSheet(windowShownBesideSideSheet: string?) -- 1 equivalent call inferred from this helper
	if windowShownBesideSideSheet == nil then
		return false
	end

	local sideSheetConfigStore = GetSideSheetConfigStore(false)
	if sideSheetConfigStore.getWindowShownBesideSideSheet(false) == windowShownBesideSideSheet then
		return true
	end

	return FFlagSideSheetOpenPeoplePage
		and windowShownBesideSideSheet == Constants.IntegrationIds.People
		and sideSheetConfigStore.getIsPeoplePageOpen(false)
end

local function activateBesideSideSheet(windowShownBesideSideSheet: string?, sideSheetOpenBehavior, onActivated)
	if isIntegrationShownBesideSideSheet(windowShownBesideSideSheet) then -- inferred equivalent call
		if sideSheetBesideMenuPolicy.isWindowBesideSideSheet(sideSheetOpenBehavior) then
			registerInGameMenuPeoplePageActions.closeWindowShownBesideSideSheet()
		else
			registerInGameMenuPeoplePageActions.closeMenuShownBesideSideSheet()
		end
		return
	end

	local sideSheetConfigStore = GetSideSheetConfigStore(false)

	if FFlagSideSheetOpenPeoplePage then
		sideSheetConfigStore.setDidSideSheetOpenWithPeoplePage(false)
	end
	registerInGameMenuPeoplePageActions.closeWindowShownBesideSideSheet()

	local windowBesideSideSheet = sideSheetBesideMenuPolicy.isWindowBesideSideSheet(sideSheetOpenBehavior)
	if windowBesideSideSheet then
		sideSheetConfigStore.setWindowShownBesideSideSheet(windowShownBesideSideSheet)
	end
	onActivated()
	if windowBesideSideSheet then
		registerInGameMenuPeoplePageActions.closeMenuShownBesideSideSheet()
	end
end

local function activateAndCloseSideSheet(onActivated) -- 1 equivalent call inferred from this helper
	onActivated()
	if FFlagSideSheetOpenPeoplePage then
		closePeoplePageOpenedWithSideSheet()
	end
	toggleSideSheet(false)
	SidesheetAnalytics.logSidesheetClosed(AnalyticsConstants.Source.ItemSelected)
end

local function VerticalItem(props)
	local onActivated = React.useCallback(
		function()
			if
				FFlagKeepSideSheetOpenBesideMenu
				and not sideSheetBesideMenuPolicy.shouldCloseSideSheetOnItemActivated(props.sideSheetOpenBehavior)
			then
				activateBesideSideSheet(props.integrationId, props.sideSheetOpenBehavior, props.onActivated)
			else
				activateAndCloseSideSheet(props.onActivated) -- inferred equivalent call
			end
		end,
		if FFlagKeepSideSheetOpenBesideMenu then { props.onActivated, props.sideSheetOpenBehavior } else { props.onActivated }
	)

	local ref = React.useRef(nil)
	local ref2 = React.useCallback(function(current)
		ref.current = current
		if current and props.firstIntegrationToFocusCallback then
			props.firstIntegrationToFocusCallback(current)
		end
	end, { props.firstIntegrationToFocusCallback })

	local createElement = React.createElement

	local layoutOrder = props.layoutOrder
	local selection

	if props.disableGamepadDirections then
		selection = {
			NextSelectionRight = if props.disableGamepadDirections.right then ref else nil,
			NextSelectionLeft = if props.disableGamepadDirections.left then ref else nil,
		}
	else
		selection = nil
	end

	local props2 = {
		tag = "row align-y-center gap-none size-full-1000 padding-left-xsmall radius-medium",
		LayoutOrder = layoutOrder,
		onActivated = onActivated,
		selection = selection,
		ref = ref2,
	}

	return createElement(View, props2, {
		IconContainer = React.createElement(
			View,
			{ tag = "align-x-center align-y-center size-1000", LayoutOrder = 1 },
			{
				Icon = props.icon({ visible = true }),
			}
		),
		Label = React.createElement(Text, {
			LayoutOrder = 2,
			Text = props.label,
			tag = "auto-xy padding-x-small text-label-medium text-align-x-left text-truncate-split content-emphasis",
		}),
	})
end

return React.memo(VerticalItem)