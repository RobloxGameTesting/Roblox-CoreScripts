local parent = script.Parent
local Chrome = require(parent.Chrome)
local Signals = require(parent.Signals)
local createLazyComponent = require(parent.RoactUtils).Components.createLazyComponent

local toggleSideSheet = require(script.Utils.toggleSideSheet)
local getSideSheetVisibility = require(script.Utils.getSideSheetVisibility)
local registerInGameMenuPeoplePageActions = require(script.Utils.registerInGameMenuPeoplePageActions)
local registerSideSheetIntegrations = require(script.Utils.registerSideSheetIntegrations)
local setIsRespawnEnabled = require(script.Utils.setIsRespawnEnabled)
local Enums = require(script.Common.Enums)
local Constants = require(script.Common.Constants)
local Flags = require(script.Flags)
local scheduleSideSheetCreation = require(script.Utils.scheduleSideSheetCreation)

local isStartup = Flags.FIntSideSheetLoadBehavior == Constants.SideSheetLoadBehavior.Startup
local SideSheet = if isStartup then require(script.SideSheet) else nil

local accountUpsell = if isStartup
	then require(script.Components.AccountUpsell)
	else createLazyComponent(function()
		return require(script.Components.AccountUpsell)
	end)

local function createSideSheet(p, p2, p3)
	return require(script.SideSheet).createSideSheet(p, p2, p3)
end

local function getDidSideSheetOpenWithPeoplePage(p)
	return require(script.Utils.getDidSideSheetOpenWithPeoplePage)(p)
end

local function setDidSideSheetOpenWithPeoplePage(didSideSheetOpenWithPeoplePage: boolean)
	require(script.Stores.GetSideSheetConfigStore)(false).setDidSideSheetOpenWithPeoplePage(didSideSheetOpenWithPeoplePage)
end

local function getHasRoomForPeoplePage(p, p2: number?)
	if Flags.FFlagKeepSideSheetOpenBesideMenu then
		return require(script.Utils.getHasRoomForPeoplePage)(p, p2)
	end
	return require(script.Utils.getHasRoomForPeoplePage)()
end

local function getIsPeoplePageOpen(p)
	return require(script.Utils.getIsPeoplePageOpen)(p)
end

local function getSideSheetAnimationDuration()
	return require(script.Utils.getSideSheetAnimationDuration)()
end

local function useDeferUntilSideSheetSettled(predicate: boolean, flag: boolean)
	return require(script.Hooks.useDeferUntilSideSheetSettled)(predicate, flag)
end

local function getSideSheetDrawerWidth(p)
	return require(script.Utils.getSideSheetDrawerWidth)(p)
end

local function getSideSheetMenuPageHeight(p: number, p2: number)
	return require(script.Utils.getSideSheetMenuPageHeight)(p, p2)
end

local function getSideSheetMenuPageWidth(p: number, p2: number, p3: number)
	return require(script.Utils.getSideSheetMenuPageWidth)(p, p2, p3)
end

local function setupInGameMenuPeoplePageActions(p)
	require(script.Utils.setupInGameMenuPeoplePageActions)(p)
end

local function setupPeoplePageOpenTracking(p)
	require(script.Utils.setupPeoplePageOpenTracking)(p)
end

local function closePeoplePageWhenNoRoomBesideSideSheet(p: number)
	return require(script.Utils.closePeoplePageWhenNoRoomBesideSideSheet)(p)
end

local function doesMenuPageCloseSideSheet(p: string?)
	return require(script.Utils.doesMenuPageCloseSideSheet)(p)
end

local function doesMenuStayOpenAloneOnSideSheetRelease(flag: boolean, p: string?, p2: number?)
	return require(script.Utils.sideSheetBesideMenuPolicy).doesMenuStayOpenAloneOnSideSheetRelease(
		flag,
		p,
		p2
	)
end

local function getAreaBesideSideSheet(p: number, p2: number, p3)
	if Flags.FFlagKeepSideSheetOpenBesideMenu then
		return require(script.Utils.sideSheetBesideMenuPolicy).getAreaBesideSideSheet(p, p2, p3)
	end
	return require(script.Utils.sideSheetBesideMenuPolicy).getAreaBesideSideSheet(p, p2)
end

local function getBesideSideSheetWindowArea(p)
	if Flags.FFlagKeepSideSheetOpenBesideMenu then
		return require(script.Utils.sideSheetBesideMenuPolicy).getBesideSideSheetWindowArea(p)
	end
	return require(script.Utils.sideSheetBesideMenuPolicy).getBesideSideSheetWindowArea()
end

local function getClaimedWindowAreaBesideSideSheet(p: string, p2)
	return require(parent.InExperienceSideSheetStore.getClaimedWindowAreaBesideSideSheet)(p, p2)
end

local function getWindowPositionBesideSideSheet(p, udim: UDim2, vector2: Vector2, vector2_2: Vector2)
	return require(script.Utils.sideSheetBesideMenuPolicy).getWindowPositionBesideSideSheet(
		p,
		udim,
		vector2,
		vector2_2
	)
end

local function isWindowBesideSideSheet(p)
	return require(script.Utils.sideSheetBesideMenuPolicy).isWindowBesideSideSheet(p)
end

local function getIsMenuShownBesideSideSheet(p)
	return require(script.Stores.GetSideSheetConfigStore)(p).getIsMenuShownBesideSideSheet(p)
end

local function setIsMenuShownBesideSideSheet(isMenuShownBesideSideSheet: boolean)
	require(script.Stores.GetSideSheetConfigStore)(false).setIsMenuShownBesideSideSheet(isMenuShownBesideSideSheet)
end

local function getWindowShownBesideSideSheet(p)
	return require(parent.InExperienceSideSheetStore.windowShownBesideSideSheet).getWindowShownBesideSideSheet(p)
end

local function setWindowShownBesideSideSheet(windowShownBesideSideSheet: string?)
	require(parent.InExperienceSideSheetStore.windowShownBesideSideSheet).setWindowShownBesideSideSheet(windowShownBesideSideSheet)
end

local function setupMenuBesideSideSheet(p)
	require(script.Utils.setupMenuBesideSideSheet)(p)
end

local function logSidesheetClosed(p: string)
	require(script.Analytics.SidesheetAnalytics).logSidesheetClosed(p)
end

local function shouldDismissPairedSideSheetAfterInvite(flag: boolean, flag2: boolean, flag3: boolean)
	return require(script.Utils.shouldDismissPairedSideSheetAfterInvite)(
		flag,
		flag2,
		flag3
	)
end

return {
	Enums = Enums,
	Constants = Constants,
	Analytics = require(script.Analytics.AnalyticsConstants),
	Flags = Flags,
	SideSheet = SideSheet,
	SideSheetTraversalButton =
		if Flags.FFlagMoveTraversalButtonToSideSheet then require(script.Components.SideSheetTraversalButton) else nil,

	AccountUpsell = accountUpsell,
	RobuxWidget = createLazyComponent(function()
		return require(script.RobuxWidget)
	end),

	createSideSheet = createSideSheet,
	scheduleSideSheetCreation = scheduleSideSheetCreation,
	toggleSideSheet = toggleSideSheet,
	getDidSideSheetOpenWithPeoplePage = getDidSideSheetOpenWithPeoplePage,
	setDidSideSheetOpenWithPeoplePage = setDidSideSheetOpenWithPeoplePage,
	getHasRoomForPeoplePage = getHasRoomForPeoplePage,
	getIsPeoplePageOpen = getIsPeoplePageOpen,
	getSideSheetAnimationDuration = getSideSheetAnimationDuration,
	useDeferUntilSideSheetSettled = useDeferUntilSideSheetSettled,
	getSideSheetDrawerWidth = getSideSheetDrawerWidth,
	getSideSheetMenuPageHeight = getSideSheetMenuPageHeight,
	getSideSheetMenuPageWidth = getSideSheetMenuPageWidth,
	getSideSheetVisibility = getSideSheetVisibility,
	registerInGameMenuPeoplePageActions = registerInGameMenuPeoplePageActions,
	registerSideSheetIntegrations = registerSideSheetIntegrations,
	setupInGameMenuPeoplePageActions = setupInGameMenuPeoplePageActions,
	setupPeoplePageOpenTracking = setupPeoplePageOpenTracking,
	closePeoplePageWhenNoRoomBesideSideSheet = closePeoplePageWhenNoRoomBesideSideSheet,
	doesMenuPageCloseSideSheet = doesMenuPageCloseSideSheet,
	doesMenuStayOpenAloneOnSideSheetRelease = doesMenuStayOpenAloneOnSideSheetRelease,
	getAreaBesideSideSheet = getAreaBesideSideSheet,
	getBesideSideSheetWindowArea = getBesideSideSheetWindowArea,
	getClaimedWindowAreaBesideSideSheet = getClaimedWindowAreaBesideSideSheet,
	getWindowPositionBesideSideSheet = getWindowPositionBesideSideSheet,
	getWindowShownBesideSideSheet = getWindowShownBesideSideSheet,
	isWindowBesideSideSheet = isWindowBesideSideSheet,
	getIsMenuShownBesideSideSheet = getIsMenuShownBesideSideSheet,
	setIsMenuShownBesideSideSheet = setIsMenuShownBesideSideSheet,
	setWindowShownBesideSideSheet = setWindowShownBesideSideSheet,
	setupMenuBesideSideSheet = setupMenuBesideSideSheet,
	setIsRespawnEnabled = setIsRespawnEnabled,
	logSidesheetClosed = logSidesheetClosed,
	shouldDismissPairedSideSheetAfterInvite = shouldDismissPairedSideSheetAfterInvite,
	["jest.config"] = script["jest.config"],
}