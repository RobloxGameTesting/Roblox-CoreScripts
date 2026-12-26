local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")

local React = require(CorePackages.Packages.React)
local Foundation = require(CorePackages.Packages.Foundation)
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local InExperienceOffers = require(CorePackages.Workspace.Packages.InExperienceOffers)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local useMappedSignal = require(CorePackages.Workspace.Packages.Chrome).Hooks.useMappedSignal

local FFlagOfferNotifyOnGlobalIcon = SharedFlags.FFlagOfferNotifyOnGlobalIcon
local FFlagHideOfferNotificationsWhenShopEmpty = SharedFlags.FFlagHideOfferNotificationsWhenShopEmpty
local InExperienceShop
local toggleInExperienceShopWindow
if FFlagOfferNotifyOnGlobalIcon then
	InExperienceShop = require(CorePackages.Workspace.Packages.InExperienceShop)

	toggleInExperienceShopWindow = require(Chrome.Integrations.InExperienceShop.ShopWindowLayout).toggleInExperienceShopWindow
end

local Service = require(Chrome.Service)
local FFlagLogFreeTrialDotAndMenuItemClick = require(Chrome.Flags.FFlagLogFreeTrialDotAndMenuItemClick)
local Constants = require(Chrome.ChromeShared.Unibar.Constants)
local TooltipContext = require(Chrome.ChromeShared.Unibar.Tooltips.TooltipContext)
local useIsTooltipTurn = require(Chrome.ChromeShared.Unibar.Tooltips.useIsTooltipTurn)

local EducationalTooltip = Foundation.EducationalTooltip
local OverlayProvider = Foundation.OverlayProvider
local ButtonVariant = Foundation.Enums.ButtonVariant
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign

local FeatureKeys = InExperienceOffers.FeatureKeys
local getOffersStore = InExperienceOffers.getOffersStore
local isNotificationEligible = InExperienceOffers.Utils.isNotificationEligible
local selectActiveOffer = InExperienceOffers.Utils.selectActiveOffer
local useOffersForKey = InExperienceOffers.Hooks.useOffersForKey
local useShopHasItems = InExperienceOffers.Hooks.useShopHasItems
local useSignalState = SignalsReact.useSignalState

local defineFastInt = game:DefineFastInt("MenuOfferTooltipPriority", 1500)
local defineFastInt2 = game:DefineFastInt("MenuOfferTooltipShowDelayMs", 1500)
local defineFastInt3 = game:DefineFastInt("MenuOfferTooltipDismissDelayMs", 7000)

local function MenuOfferTooltipContent(props)
	local offersForKey = useOffersForKey(FeatureKeys.RobloxShop)

	local signalState = useSignalState(getOffersStore(false).getOfferExposureSnapshot)

	local activeOffer = React.useMemo(function()
		if offersForKey == nil or signalState == nil then
			return nil
		end
		local list = {}
		for _, v in offersForKey do
			if isNotificationEligible(v, signalState) then
				table.insert(list, v)
			end
		end
		return selectActiveOffer(list, "tooltip")
	end, { offersForKey, signalState })

	local state, setState = React.useState(false)

	React.useEffect(function()
		setState(props.anchorRef ~= nil and props.anchorRef.current ~= nil)
	end, { props.anchorRef })

	local state2, setState2 = React.useState(false)

	local callback = React.useCallback(function()
		setState2(true)
	end, {})

	local onActivated = React.useCallback(function()
		callback()
		local IN_EXPERIENCE_SHOP_ID = Constants.IN_EXPERIENCE_SHOP_ID
		if Service:isWindowOpen(IN_EXPERIENCE_SHOP_ID) then
			return
		end
		if Service:isIntegrationValid(IN_EXPERIENCE_SHOP_ID) then
			if FFlagLogFreeTrialDotAndMenuItemClick then
				require(Chrome.Integrations.InExperienceShop.trialIndicatorShopOpen).beginOutsideTrialIndicator()
			end
			Service:activate(IN_EXPERIENCE_SHOP_ID)
			if FFlagLogFreeTrialDotAndMenuItemClick then
				require(Chrome.Integrations.InExperienceShop.trialIndicatorShopOpen).finishOutsideTrialIndicator()
			end
			return
		end

		if toggleInExperienceShopWindow and getOffersStore(false).getIsInExperienceShopGlobalIconAvailable(false) then
			toggleInExperienceShopWindow()
		end
	end, { callback })

	local tooltip = if activeOffer ~= nil then activeOffer.presentationData.tooltip else nil
	local offerId = if activeOffer ~= nil then activeOffer.offerId else nil

	local tooltip2 = React.useContext(TooltipContext)
	local isTooltipTurn = useIsTooltipTurn("MENU_OFFER_TOOLTIP") or false

	local ref = React.useRef(tooltip2)
	React.useEffect(function()
		ref.current = tooltip2
	end, { tooltip2 })

	local entry = Service:integrations()[Constants.IN_EXPERIENCE_SHOP_ID]
	local mappedSignal = useMappedSignal(if entry then entry.availability else nil)
	local isAvailable = mappedSignal == Service.AvailabilitySignal.Available

	local signalState2 = false
	if FFlagOfferNotifyOnGlobalIcon then
		signalState2 = useSignalState(getOffersStore(false).getHasInExperienceShopOpened)
	end

	local v = FFlagHideOfferNotificationsWhenShopEmpty and not useShopHasItems()

	local v2 = tooltip ~= nil and props.visible == true and isAvailable and state and not state2
	if FFlagOfferNotifyOnGlobalIcon then
		v2 = tooltip ~= nil and props.visible == true and state and not state2 and not signalState2
	end

	if v then
		v2 = false
	end

	React.useEffect(function()
		local current = ref.current
		if not v2 or current == nil then
			return nil
		end

		current.registerTooltip(
			"MENU_OFFER_TOOLTIP",
			defineFastInt,
			defineFastInt2,
			defineFastInt3
		)

		return function()
			current.unregisterTooltip("MENU_OFFER_TOOLTIP")
		end
	end, { v2, offerId })

	local v3 = v2 and isTooltipTurn

	React.useEffect(function()
		if not v2 then
			return nil
		end

		local connection = Service:onIntegrationActivated():connect(function()
			callback()
		end)
		local menuOpenedConnection = GuiService.MenuOpened:Connect(function()
			callback()
		end)

		return function()
			connection:disconnect()
			menuOpenedConnection:Disconnect()
		end
	end, { v2, callback })

	if tooltip == nil or not v3 then
		return nil
	end

	local actions = {
		{
			text = tooltip.buttonText,
			variant = ButtonVariant.Emphasis,
			onActivated = onActivated,
		},
	}

	return React.createElement(OverlayProvider, nil, {
		Tooltip = React.createElement(EducationalTooltip, {
			anchorRef = props.anchorRef,

			title = tooltip.title .. string.rep(" ", 10),
			side = PopoverSide.Bottom,
			align = PopoverAlign.Start,
			isOpen = true,
			actions = actions,
			onClose = callback,
			onPressedOutside = callback,
			testId = "menu-offer-tooltip",
		}),
	})
end

local function MenuOfferTooltip(props)
	if FFlagOfferNotifyOnGlobalIcon then
		local signalState = useSignalState(getOffersStore(false).getIsInExperienceShopGlobalIconAvailable)

		local entry = Service:integrations()[Constants.IN_EXPERIENCE_SHOP_ID]
		local mappedSignal = useMappedSignal(if entry then entry.availability else nil)
		local isAvailable = mappedSignal == Service.AvailabilitySignal.Available

		local current = useSignalState(function(p)
			local getShopGlobalIconStore = InExperienceShop.GetShopGlobalIconStore
			return if getShopGlobalIconStore then getShopGlobalIconStore(p).getIconInstance(p) else nil
		end)
		local ref = React.useRef(current)
		ref.current = current

		if signalState then
			if ref.current ~= nil then
				return React.createElement(MenuOfferTooltipContent, {
					anchorRef = ref,
					visible = true,
				})
			end

			return nil
		end

		if not isAvailable then
			return nil
		end
	end

	return React.createElement(MenuOfferTooltipContent, props)
end

return React.memo(MenuOfferTooltip)