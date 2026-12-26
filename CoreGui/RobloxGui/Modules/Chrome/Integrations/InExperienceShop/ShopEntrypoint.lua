local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local React = require(CorePackages.Packages.React)
local Signals = require(CorePackages.Packages.Signals)
local Service = require(Chrome.Service)
local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local WindowSizeSignal = require(Chrome.ChromeShared.Service.WindowSizeSignal)
local Constants = require(Chrome.ChromeShared.Unibar.Constants)
local CommonIcon = require(Chrome.Integrations.CommonIcon)
local initializeShopMenuController = require(Chrome.Integrations.InExperienceShop.initializeShopMenuController)
local ShopChromeWrapper = require(Chrome.Integrations.InExperienceShop.ShopChromeWrapper)
local ShopWindowLayout = require(Chrome.Integrations.InExperienceShop.ShopWindowLayout)
local FFlagLogFreeTrialDotAndMenuItemClick = require(Chrome.Flags.FFlagLogFreeTrialDotAndMenuItemClick)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local MappedSignal = ChromeUtils.MappedSignal
local SideSheetOpenBehavior = Chrome2.Enums.SideSheetOpenBehavior
local SideSheetPlacement = Chrome2.Enums.SideSheetPlacement

local InExperienceShop = require(CorePackages.Workspace.Packages.InExperienceShop)
local FFlagEnableFreeTrialBlueDot = InExperienceShop.FFlagEnableFreeTrialBlueDot
local FFlagEnableShopPrefetch = InExperienceShop.FFlagEnableShopPrefetch
local FFlagHideShopMenuOnFailure = InExperienceShop.FFlagHideShopMenuOnFailure
local FFlagCenterInExperienceShopWindow = InExperienceShop.FFlagCenterInExperienceShopWindow
local FFlagFixInExperienceShopCursorLock = InExperienceShop.FFlagFixInExperienceShopCursorLock
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableMenuTrailingBadge = SharedFlags.FFlagEnableMenuTrailingBadge
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu
local FFlagShowOfferBadge = SharedFlags.FFlagShowOfferBadge
local FFlagExperienceShopNewIconography = InExperienceShop.FFlagExperienceShopNewIconography

local FFlagEnableAnyFreeTrialToolTip = require(CorePackages.Workspace.Packages.InExperienceShop.FFlagEnableAnyFreeTrialToolTip)
local FFlagEnableFreeTrialShopMenuBadge = InExperienceShop.FFlagEnableFreeTrialShopMenuBadge
local FFlagMenuBadgePreferFreeTrialOverOffer = InExperienceShop.FFlagMenuBadgePreferFreeTrialOverOffer

local shopCoreGuiToggleSupported = game:GetEngineFeature("ShopCoreGuiToggleSupported")
local enableOpenShopSignal = game:GetEngineFeature("EnableOpenShopSignal")

local mappedSignal = MappedSignal.new(Service:onIntegrationStatusChanged(), function()
	return Service:isWindowOpen(Constants.IN_EXPERIENCE_SHOP_ID)
end)

local MAX_WINDOW_WIDTH = ShopWindowLayout.MAX_WINDOW_WIDTH
local MAX_WINDOW_HEIGHT = ShopWindowLayout.MAX_WINDOW_HEIGHT

local windowSizeSignal = WindowSizeSignal.new(MAX_WINDOW_WIDTH, MAX_WINDOW_HEIGHT, false, true)

local localStorageKey = game:DefineFastString(
	"InExperienceShopNewBadgeStorageKey",
	"InExperienceShopNewBadgeStorageKey"
)

local defineFastInt = game:DefineFastInt("NewBadgeDismissalMaxCountInExperienceShop", 5)
local defineFastFlag = game:DefineFastFlag("EnableNewBadgeInExperienceShop", false)
local v = defineFastFlag and FFlagEnableMenuTrailingBadge

local customText
local offerBadgeTextSignal
local dismiss
local v2
local v3
local reportActivated
if FFlagShowOfferBadge then
	local InExperienceOffers = require(CorePackages.Workspace.Packages.InExperienceOffers)

	offerBadgeTextSignal = InExperienceOffers.Utils.createOfferBadgeTextSignal(InExperienceOffers.FeatureKeys.RobloxShop)
	customText = offerBadgeTextSignal
end

if FFlagEnableFreeTrialShopMenuBadge then
	local submitFreeTrialMenuBadge = require(CorePackages.Workspace.Packages.InExperienceShop.submitFreeTrialMenuBadge)
	local fn = submitFreeTrialMenuBadge()
	local offerBadgeTextSignal2 = offerBadgeTextSignal
	v2 = fn
	v3 = offerBadgeTextSignal2
	reportActivated = submitFreeTrialMenuBadge.reportActivated
	if FFlagMenuBadgePreferFreeTrialOverOffer and offerBadgeTextSignal2 ~= nil then
		customText = function(p)
			local result = fn(p)
			if result ~= nil then
				return result
			end
			return offerBadgeTextSignal2(p)
		end
	elseif offerBadgeTextSignal2 ~= nil then
		customText = function(p)
			local result = offerBadgeTextSignal2(p)
			if result ~= nil then
				return result
			end
			return fn(p)
		end
	else
		customText = fn
	end

	dismiss = submitFreeTrialMenuBadge.dismiss

	local debounce = false
	local function reportTrialBadgeSeen()
		if debounce or fn(false) == nil then
			return
		end

		if
			not FFlagMenuBadgePreferFreeTrialOverOffer
			and offerBadgeTextSignal2 ~= nil
			and offerBadgeTextSignal2(false) ~= nil
		then
			return
		end

		if not Service:withinCurrentSubmenu(Constants.IN_EXPERIENCE_SHOP_ID) then
			return
		end
		debounce = true
		submitFreeTrialMenuBadge.reportMounted()
		submitFreeTrialMenuBadge.reportViewed()
	end

	Service:currentSubMenu():connect(function()
		if not Service:withinCurrentSubmenu(Constants.IN_EXPERIENCE_SHOP_ID) then
			debounce = false
			return
		end
		reportTrialBadgeSeen()
	end)

	local _effect = Signals.createEffect(function(p)
		fn(p)
		if not FFlagMenuBadgePreferFreeTrialOverOffer and offerBadgeTextSignal2 ~= nil then
			offerBadgeTextSignal2(p)
		end

		reportTrialBadgeSeen()
	end)
end
local menuTrailingBadgeConfig

if v or customText ~= nil then
	menuTrailingBadgeConfig = {
		localStorageKey = localStorageKey,
		maxViewCount = if v then defineFastInt else 0,
		customText = customText,
	}
else
	menuTrailingBadgeConfig = nil
end

local coreGuiEnabled
if shopCoreGuiToggleSupported then
	coreGuiEnabled = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.All)
		or StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.ExperienceShop)
else
	coreGuiEnabled = false
end

local flag = true

local function getInitialAvailability() -- 1 equivalent call inferred from this helper
	if not coreGuiEnabled or FFlagHideShopMenuOnFailure then
		flag = false
		return Service.AvailabilitySignal.Unavailable
	end
	return Service.AvailabilitySignal.Available
end

local function toggleShopWindow() -- 2 equivalent calls inferred from this helper
	if FFlagCenterInExperienceShopWindow then
		ShopWindowLayout.toggleInExperienceShopWindow()
	else
		Service:toggleWindow(Constants.IN_EXPERIENCE_SHOP_ID)
	end
end

local function isTrialMenuBadgeVisible(): boolean -- 1 equivalent call inferred from this helper
	local fn = v2
	if fn == nil or fn(false) == nil then
		return false
	end
	if not FFlagMenuBadgePreferFreeTrialOverOffer then
		local fn2 = v3
		if fn2 ~= nil and fn2(false) ~= nil then
			return false
		end
	end
	return true
end

local function reportShopOpenedFromMenuRow()
	if isTrialMenuBadgeVisible() then -- inferred equivalent call
		local reportActivated2 = reportActivated
		if reportActivated2 ~= nil then
			reportActivated2()
		end
		return
	end
	if not FFlagEnableFreeTrialBlueDot then
		return
	end
	local submitFreeTrialBlueDot = require(CorePackages.Workspace.Packages.InExperienceShop.submitFreeTrialBlueDot)
	if submitFreeTrialBlueDot.isHamburgerBlueDotShowing(false) then
		submitFreeTrialBlueDot.reportActivated()
	end
end

local function dismissTrialBadgeIfShopIsClosed() -- 2 equivalent calls inferred from this helper
	if dismiss ~= nil and not Service:isWindowOpen(Constants.IN_EXPERIENCE_SHOP_ID) then
		dismiss()
	end
end

local result = Service:register({
	initialAvailability = getInitialAvailability(), -- inferred equivalent call
	id = Constants.IN_EXPERIENCE_SHOP_ID,
	sideSheetPlacement = SideSheetPlacement.AboveFold,
	sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.WindowBesideSheet else nil,
	label = "Feature.Avatar.Action.Shop",
	cachePosition = true,
	draggable = true,

	windowSize = windowSizeSignal,
	startingWindowPosition = ShopWindowLayout.getStartingWindowPosition(),
	activated = function(_)
		if FFlagLogFreeTrialDotAndMenuItemClick then
			local trialIndicatorShopOpen = require(Chrome.Integrations.InExperienceShop.trialIndicatorShopOpen)
			if
				not Service:isWindowOpen(Constants.IN_EXPERIENCE_SHOP_ID)
				and not trialIndicatorShopOpen.isOutsideTrialIndicator()
				and Service:withinCurrentSubmenu(Constants.IN_EXPERIENCE_SHOP_ID)
			then
				reportShopOpenedFromMenuRow()
			end
		end

		dismissTrialBadgeIfShopIsClosed() -- inferred equivalent call
		toggleShopWindow() -- inferred equivalent call
	end,
	menuTrailingBadgeConfig = menuTrailingBadgeConfig,
	isActivated = mappedSignal,
	components = {
		Icon = function()
			return CommonIcon(
				FFlagExperienceShopNewIconography and "ShoppingBasket" or "BuildingStore",
				nil,
				mappedSignal
			)
		end,
		Window = function()
			return React.createElement(ShopChromeWrapper, {
				windowSize = windowSizeSignal,
				maxWindowWidth = MAX_WINDOW_WIDTH,
				maxWindowHeight = MAX_WINDOW_HEIGHT,
			})
		end,
	},
})

if FFlagFixInExperienceShopCursorLock then
	initializeShopMenuController(GuiService, mappedSignal)
end

if FFlagEnableShopPrefetch then
	local prefetchShopDataOnGameJoin = require(CorePackages.Workspace.Packages.InExperienceShop.prefetchShopDataOnGameJoin)
	if FFlagHideShopMenuOnFailure then
		task.spawn(prefetchShopDataOnGameJoin, function(flag2: boolean)
			if not flag2 then
				return
			end

			flag = true
			if coreGuiEnabled then
				result.availability:available()
			end
		end)
	else
		task.spawn(prefetchShopDataOnGameJoin)
	end
end

if FFlagEnableAnyFreeTrialToolTip then
	local submitFreeTrialTooltips = require(CorePackages.Workspace.Packages.InExperienceShop.submitFreeTrialTooltips)
	submitFreeTrialTooltips()
end

if FFlagEnableFreeTrialBlueDot then
	local submitFreeTrialBlueDot = require(CorePackages.Workspace.Packages.InExperienceShop.submitFreeTrialBlueDot)
	submitFreeTrialBlueDot()
end

if enableOpenShopSignal then
	MarketplaceService.OpenShopRequested:Connect(
		function(player)
			if player == Players.LocalPlayer then
				if FFlagHideShopMenuOnFailure and not flag then
					return
				end
				if not Service:isWindowOpen(Constants.IN_EXPERIENCE_SHOP_ID) then
					dismissTrialBadgeIfShopIsClosed() -- inferred equivalent call
					toggleShopWindow() -- inferred equivalent call
				end
			end
		end
	)
end

if shopCoreGuiToggleSupported then
	local function updateShopAvailability() -- 1 equivalent call inferred from this helper
		if coreGuiEnabled and (not FFlagHideShopMenuOnFailure or flag) then
			result.availability:available()
		else
			if Service:isWindowOpen(Constants.IN_EXPERIENCE_SHOP_ID) then
				Service:toggleWindow(Constants.IN_EXPERIENCE_SHOP_ID)
			end
			result.availability:unavailable()
		end
	end

	ChromeUtils.setCoreGuiAvailability(result, Enum.CoreGuiType.ExperienceShop, function(p)
		coreGuiEnabled = p
		updateShopAvailability() -- inferred equivalent call
	end)
end

return result