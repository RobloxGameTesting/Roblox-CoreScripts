local HttpService = game:GetService("HttpService")

local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local useNetworking = AvatarExperienceCommon.Hooks.useNetworking
local useLocalization = require(parent.Localization).Hooks.useLocalization

local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local sendUnifiedEventLog = AvatarExperienceAnalytics.sendUnifiedEventLog
local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums
local UnifiedLoggingElementNameEnums = AvatarExperienceAnalytics.Enums.UnifiedLoggingElementNameEnums
local UnifiedLoggingSurface = AvatarExperienceNavigation.Enums.UnifiedLoggingSurface

local MarketplaceOffersBannerTypes = require(AvatarExperienceCatalog.Api.GetMarketplaceOffersBanner.MarketplaceOffersBannerTypes)
local marketplaceOffersBannerDisplay = require(AvatarExperienceCatalog.Api.GetMarketplaceOffersBanner.marketplaceOffersBannerDisplay)
local useAXCatalogStoreContext = require(AvatarExperienceCatalog.Context.useAXCatalogStoreContext)
local createCatalogOffersBannerStore = require(AvatarExperienceCatalog.Stores.createCatalogOffersBannerStore)
local catalogOffersBannerImpressionsStore = require(AvatarExperienceCatalog.Stores.catalogOffersBannerImpressionsStore)
local useCatalogOffersBannerDismissHydration = require(AvatarExperienceCatalog.Hooks.useCatalogOffersBannerDismissHydration)
local useCatalogOffersBannerOffersFetch = require(AvatarExperienceCatalog.Hooks.useCatalogOffersBannerOffersFetch)
local catalogOffersBannerAppStorage = require(AvatarExperienceCatalog.Utils.catalogOffersBannerAppStorage)

local CatalogOffersBannerView = require(script.Parent.CatalogOffersBannerView)
local CatalogOffersBannerOfferModals = require(script.Parent.CatalogOffersBannerOfferModals)

local getMarketplaceOffersBannerOfferDisplayId = marketplaceOffersBannerDisplay.getMarketplaceOffersBannerOfferDisplayId
local getMarketplaceOffersBannerOfferDisplayTitle = marketplaceOffersBannerDisplay.getMarketplaceOffersBannerOfferDisplayTitle

local useTokens = Foundation.Hooks.useTokens
local useSignalState = SignalsReact.useSignalState

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXCatalogOffersAutoOpenFTUXSheet = AvatarExperienceFlags.FFlagAXCatalogOffersAutoOpenFTUXSheet
local FFlagAXUpdateOffersEndsUIWithBadge = AvatarExperienceFlags.FFlagAXUpdateOffersEndsUIWithBadge

local function blendShiftFillForOpaqueGuiObject(shift_200, color: Color3): Color3
	local remaining = 1 - math.clamp(shift_200.Transparency, 0, 1)
	return Color3.new(
		shift_200.Color3.R * remaining + color.R * (1 - remaining),
		shift_200.Color3.G * remaining + color.G * (1 - remaining),
		shift_200.Color3.B * remaining + color.B * (1 - remaining)
	)
end

local function useCatalogOffersBannerViewModel(props)
	local axCatalogStoreContext = useAXCatalogStoreContext()

	local catalogOffersBannerStore = axCatalogStoreContext.catalogOffersBannerStore

	local networking = useNetworking()
	local tokens = useTokens()

	local state, setState = React.useState(nil)

	local modal, setModal = React.useState(nil)
	local offersModalOpen, setOffersModalOpen = React.useState(false)
	local termsModalOpen, setTermsModalOpen = React.useState(false)

	local localization = useLocalization({ okModalButton = "CommonUI.Controls.Action.OK" })

	local onCloseOffersModal = React.useCallback(function()
		setTermsModalOpen(false)
		setOffersModalOpen(false)
		setModal(nil)
	end, {})

	local callback = React.useCallback(function()
		if state and state.modal then
			catalogOffersBannerAppStorage.writeSeenOfferSheetForCurrentOffer(getMarketplaceOffersBannerOfferDisplayId(state))
			setModal(state.modal)
			setOffersModalOpen(true)
		end
	end, { state })

	local onOpenTermsModal = React.useCallback(function()
		setTermsModalOpen(true)
	end, {})

	local onCloseTermsModal = React.useCallback(function()
		setTermsModalOpen(false)
	end, {})

	local signalState = useSignalState(catalogOffersBannerStore.getPayload)
	local signalState2 = useSignalState(catalogOffersBannerStore.getDismissed)

	React.useLayoutEffect(function()
		local visibleOffer
		if signalState ~= nil then
			visibleOffer = catalogOffersBannerAppStorage.resolveVisibleOffer(signalState)
		end
		setState(visibleOffer)
	end, { signalState })

	local marketplaceOffersBannerOfferDisplayId = if state then getMarketplaceOffersBannerOfferDisplayId(state) else nil
	React.useEffect(function()
		if state == nil or state.modal == nil then
			return
		end
		if modal ~= nil then
			return
		end
		local marketplaceOffersBannerOfferDisplayId = getMarketplaceOffersBannerOfferDisplayId(state)

		if
			FFlagAXCatalogOffersAutoOpenFTUXSheet
			and catalogOffersBannerAppStorage.shouldAutoOpenOfferSheetForCurrentOffer(marketplaceOffersBannerOfferDisplayId)
		then
			catalogOffersBannerAppStorage.writeSeenOfferSheetForCurrentOffer(marketplaceOffersBannerOfferDisplayId)
			setModal(state.modal)
			setOffersModalOpen(true)
		end
	end, { modal, state, marketplaceOffersBannerOfferDisplayId })

	useCatalogOffersBannerDismissHydration(catalogOffersBannerStore, signalState)

	useCatalogOffersBannerOffersFetch(catalogOffersBannerStore, networking)

	local marketplaceOffersBannerOfferDisplayTitle =
		if state ~= nil then getMarketplaceOffersBannerOfferDisplayTitle(state) else nil

	React.useEffect(function()
		local onBannerVisibleChanged = props.onBannerVisibleChanged
		if onBannerVisibleChanged then
			onBannerVisibleChanged(marketplaceOffersBannerOfferDisplayTitle ~= nil and not signalState2)
		end
	end, { signalState2, marketplaceOffersBannerOfferDisplayTitle, props.onBannerVisibleChanged })

	React.useEffect(function()
		if
			not signalState2
			and state
			and marketplaceOffersBannerOfferDisplayTitle
			and state.offerId
			and not catalogOffersBannerImpressionsStore.hasSeenOfferId(state.offerId)
		then
			catalogOffersBannerImpressionsStore.addOfferId(state.offerId)
			sendUnifiedEventLog({
				action = UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_IMPRESSION,
				surface = UnifiedLoggingSurface.CATALOG,
				elementName = UnifiedLoggingElementNameEnums.CATALOG_OFFERS_BANNER,
				elementMetadata = HttpService:JSONEncode({ offerId = state.offerId }),
			})
		end
	end, { signalState2, state, marketplaceOffersBannerOfferDisplayTitle })

	if signalState2 or signalState == nil or state == nil or marketplaceOffersBannerOfferDisplayTitle == nil then
		return { status = "hidden" }
	end
	local offerModalTapAreaEnabled = state.modal ~= nil

	local modals
	if modal then
		modals = React.createElement(CatalogOffersBannerOfferModals, {
			modal = modal,
			offersModalOpen = offersModalOpen,
			termsModalOpen = termsModalOpen,
			okButtonText = localization.okModalButton,
			onCloseOffersModal = onCloseOffersModal,
			onOpenTermsModal = onOpenTermsModal,
			onCloseTermsModal = onCloseTermsModal,
		})
	end

	local function onCloseActivated()
		catalogOffersBannerAppStorage.writeDismissedForCurrentOffer(getMarketplaceOffersBannerOfferDisplayId(state))
		local visibleOffer = catalogOffersBannerAppStorage.resolveVisibleOffer(signalState)
		setState(visibleOffer)
		if visibleOffer == nil then
			catalogOffersBannerStore.setDismissed(true)
		end
	end

	local v
	if FFlagAXUpdateOffersEndsUIWithBadge then
		v = {
			Color3 = blendShiftFillForOpaqueGuiObject(
				tokens.Color.Shift.Shift_200,
				tokens.Color.Surface.Surface_0.Color3
			),
			Transparency = 0,
		}
	end

	return {
		status = "visible",
		viewProps = {
			rootTags = FFlagAXUpdateOffersEndsUIWithBadge and "col auto-y size-full-0"
				or "col auto-y size-full-0 bg-shift-200",

			backgroundStyle = if FFlagAXUpdateOffersEndsUIWithBadge then v else nil,
			Size = props.Size,
			Position = props.Position,
			iconName = state.icon,
			expirationTimeInUTC = if FFlagAXUpdateOffersEndsUIWithBadge then state.expirationTimeInUTC else nil,
			iconEmphasisStyle = tokens.Color.System.Emphasis,
			titleContentEmphasisStyle = tokens.Color.Content.Emphasis,
			titleText = marketplaceOffersBannerOfferDisplayTitle,
			onCloseActivated = onCloseActivated,
			offerModalTapAreaEnabled = offerModalTapAreaEnabled,
			onOfferBannerActivated = if offerModalTapAreaEnabled then callback else nil,
		},
		modals = modals,
	}
end

return useCatalogOffersBannerViewModel