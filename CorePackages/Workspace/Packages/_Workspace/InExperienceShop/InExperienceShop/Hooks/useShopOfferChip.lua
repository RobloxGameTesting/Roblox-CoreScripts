local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local SharedFlags = require(parent.SharedFlags)
local FFlagHideOfferNotificationsWhenShopEmpty = SharedFlags.FFlagHideOfferNotificationsWhenShopEmpty

local InExperienceOffers = require(parent.InExperienceOffers)
local useOffersForKey = InExperienceOffers.Hooks.useOffersForKey
local selectActiveOffer = InExperienceOffers.Utils.selectActiveOffer
local useRemainingTimeText = InExperienceOffers.Hooks.useRemainingTimeText
local useShopHasItems = InExperienceOffers.Hooks.useShopHasItems
local OfferDialogState = require(InExperienceShop.Components.OfferDialogs.OfferDialogState)
local useCloseOnCoreMenu = require(InExperienceShop.Hooks.useCloseOnCoreMenu)
local useOfferModalText = require(InExperienceShop.Hooks.useOfferModalText)
local FFlagShopCloseOfferDialogOnCoreMenu = require(InExperienceShop.Flags.FFlagShopCloseOfferDialogOnCoreMenu)
local FFlagShowLargerOfferBannerOnDesktop2 = require(InExperienceShop.Flags.FFlagShowLargerOfferBannerOnDesktop2)

local function useShopOfferChip(p: string, flag: boolean?)
	local offersForKey = useOffersForKey(p)
	local activeOffer = React.useMemo(function()
		return selectActiveOffer(offersForKey, "banner")
	end, { offersForKey })

	local banner = if activeOffer ~= nil then activeOffer.presentationData.banner else nil

	local timeRemaining = useRemainingTimeText(activeOffer and activeOffer.expirationTimeInUTC or nil)

	local showOfferChip = activeOffer ~= nil and timeRemaining ~= nil

	if FFlagHideOfferNotificationsWhenShopEmpty and not useShopHasItems() then
		showOfferChip = false
	end

	local localization = useLocalization({
		offerEndTime = {
			"Feature.InExperienceShop.Label.OfferEndTime",
			offer = if banner ~= nil then banner.title else "",
			timeRemaining = timeRemaining or "",
		},
	})

	local offerChipText
	local icon
	if showOfferChip and banner ~= nil then
		offerChipText = if flag then banner.title else localization.offerEndTime
		icon = banner.icon
	end
	local modal = if banner ~= nil then banner.modal else nil
	local expirationTimeInUTC = if activeOffer ~= nil then activeOffer.expirationTimeInUTC else nil
	local offerModalText

	if FFlagShowLargerOfferBannerOnDesktop2 then
		offerModalText = useOfferModalText(if modal then modal.body else "", if modal then timeRemaining else nil)
	else
		offerModalText = {
			bodyText = if modal then modal.body else "",
			viewTermsText = "",
		}
	end

	local offerDialog, setOfferDialog = React.useState(OfferDialogState.None)

	local onOfferChipActivated = React.useCallback(function()
		setOfferDialog(OfferDialogState.Details)
	end, {})
	local onOfferViewTerms = React.useCallback(function()
		setOfferDialog(OfferDialogState.Terms)
	end, {})

	local callback = React.useCallback(function()
		setOfferDialog(OfferDialogState.None)
	end, {})

	if FFlagShopCloseOfferDialogOnCoreMenu then
		useCloseOnCoreMenu(callback)
	end

	return {
		showOfferChip = showOfferChip,
		offerChipText = offerChipText,
		offerChipIcon = icon,
		offerModal = modal,
		offerExpirationTimeInUTC = expirationTimeInUTC,
		offerBodyText = offerModalText.bodyText,
		offerViewTermsText = offerModalText.viewTermsText,
		offerDialog = offerDialog,
		onOfferChipActivated = onOfferChipActivated,
		onOfferViewTerms = onOfferViewTerms,
		onOfferShopNow = callback,
		onOfferDetailsClose = callback,
		onOfferTermsClose = callback,
	}
end

return useShopOfferChip