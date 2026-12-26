local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local mutedError = require(parent.Loggers).mutedError
local tutils = require(parent.tutils)
local SignalsReact = require(parent.SignalsReact)
local ToastRodux = require(parent.ToastRodux)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local postCartPricingForOffers = require(AvatarExperienceCatalog.Api.PostCartPricingForOffers.postCartPricingForOffers)
local useAXCatalogStoreContext = require(AvatarExperienceCatalog.Context.useAXCatalogStoreContext)
local decodeLuauUnicodeEscapes = require(AvatarExperienceCatalog.Api.GetMarketplaceOffersBanner.decodeLuauUnicodeEscapes)

local ToastType = ToastRodux.Enums.ToastType
local DiscountTypeEnum = AvatarExperienceCommon.Enums.DiscountTypeEnum
local useSignalState = SignalsReact.useSignalState
local useNetworking = AvatarExperienceCommon.Hooks.useNetworking
local SetCurrentToastMessage = ToastRodux.Actions.SetCurrentToastMessage
local Constants = AvatarExperienceCommon.Constants

local defineFastFlag = game:DefineFastFlag("AXDoNotPass356FetchCartPricing", false)

local function buildItemsForOffersCartPricingRequest(items)
	local itemsForOffersCartPricingRequest = {}
	for _, item in items do
		local flag = item.selectedTimedOptionDays == nil or item.selectedTimedOptionDays == 0
		if not defineFastFlag or item.itemId ~= Constants.AVATAR_BLOCKY_DEFAULT_BUNDLE_ID then
			table.insert(itemsForOffersCartPricingRequest, {
				collectibleItemId = item.collectibleItemId,
				collectibleProductId = item.collectibleProductId,
				isPermanent = item.selectedTimedOptionDays == nil or item.selectedTimedOptionDays == 0,
				rentalDays = if not flag then item.selectedTimedOptionDays else nil,
			})
		end
	end
	return itemsForOffersCartPricingRequest
end

local function getOffersAvailableMap(availableOffers)
	local availableOffersByOfferId = {}
	if availableOffers ~= nil then
		for _, availableOffer in availableOffers do
			availableOffersByOfferId[availableOffer.offerId] = availableOffer
			if availableOffer.localizedDescription then
				availableOffer.localizedDescription = decodeLuauUnicodeEscapes(availableOffer.localizedDescription)
			end
		end
	end
	return availableOffersByOfferId
end

local function calculateTotalDiscountFromSelectedOffers(items, offersAvailableMap)
	local offerIdSet = {}
	for _, offersAvailable in offersAvailableMap do
		if offersAvailable.selected then
			offerIdSet[offersAvailable.offerId] = true
		end
	end

	local totalDiscountFromSelectedOffers = 0
	for _, item in items do
		local discountInformation = item.discountInformation
		if discountInformation == nil or discountInformation.discounts == nil then
			continue
		end
		for _, discount in discountInformation.discounts do
			if offerIdSet[discount.discountCampaign] then
				totalDiscountFromSelectedOffers += discount.robuxDiscountAmount
			end
		end
	end
	return totalDiscountFromSelectedOffers
end

local function getDiscountedItemsFromItemsData(items, offersAvailableMap)
	local discountedItems = {}
	for _, item in items do
		local offerIdsApplied = {}
		if item.discountInformation and item.discountInformation.discounts then
			for _, discount in item.discountInformation.discounts do
				if
					offersAvailableMap[discount.discountCampaign]
					and offersAvailableMap[discount.discountCampaign].selected
				then
					table.insert(offerIdsApplied, discount.discountCampaign)
				end
			end
		end

		discountedItems[item.collectibleItemId] = {
			collectibleItemId = item.collectibleItemId,
			priceInRobux = item.priceInRobux,
			discountInformation = item.discountInformation,
			offerIdsApplied = offerIdsApplied,
		}
	end
	return discountedItems
end

local function getAllDiscountSummaryEntries(items, offersAvailableMap)
	local allDiscountSummaryEntries = {}
	for _, item in items do
		local discountInformation = item.discountInformation
		if discountInformation == nil or discountInformation.discounts == nil then
			continue
		end
		for _, discount in discountInformation.discounts do
			if offersAvailableMap[discount.discountCampaign] ~= nil then
				table.insert(allDiscountSummaryEntries, {
					type = DiscountTypeEnum.Uncategorized,
					amountInRobux = discount.robuxDiscountAmount,
					percent = discount.robuxDiscountPercentage,
					localizedDiscountAttribution = discount.localizedDiscountAttribution,
				})
			end
		end
	end
	return allDiscountSummaryEntries
end

local v = {}

local function useOffersCartPricingCalculationsForCartItems(items, flag: boolean, flag2: boolean)
	local axCatalogStoreContext = useAXCatalogStoreContext()
	local catalogOffersBannerStore = axCatalogStoreContext.catalogOffersBannerStore
	local networking = useNetworking()
	local dispatch = useDispatch()

	local signalState = useSignalState(catalogOffersBannerStore.getPayload)
	local state, setState = React.useState(nil)
	local offersAvailable, setOffersAvailable = React.useState({})
	local discountedItemsFromOffers, setDiscountedItemsFromOffers = React.useState({})
	local totalSelectedOffersDiscount, setTotalSelectedOffersDiscount = React.useState(0)

	local discountSummaryEntriesFromOffers, setDiscountSummaryEntriesFromOffers = React.useState({})
	local ref = React.useRef(false)

	local itemsForOffersCartPricingRequest = buildItemsForOffersCartPricingRequest(items)
	local ref2 = React.useRef({})

	local localization = useLocalization({
		fetchFailed = "Feature.Catalog.Title.Checkout.OfferFailedToFetch",
		toggleFailed = "Feature.Catalog.Title.Checkout.OfferFailedToUpdate",
	})

	local callback = React.useCallback(function(toastMessage)
		local currentToastMessage = {
			isLocalized = true,
			toastMessage = toastMessage,
			toastType = ToastType.NetworkingError,
		}
		dispatch(SetCurrentToastMessage(currentToastMessage))
	end, { dispatch })

	React.useEffect(function()
		if
			not signalState
			or not flag2
			or #itemsForOffersCartPricingRequest == 0
			or tutils.deepEqual(itemsForOffersCartPricingRequest, ref2.current)
		then
			return
		end
		ref2.current = itemsForOffersCartPricingRequest

		local result = postCartPricingForOffers(networking, {
			items = itemsForOffersCartPricingRequest,
			featureKey = "MARKETPLACE_CART",
			unselectedOffers = Cryo.Dictionary.keys(v),
		})

		result:andThen(function(data)
			if data and data.items then
				local offersAvailableMap = getOffersAvailableMap(data.availableOffers)
				setState(data.savingsSummary)
				setOffersAvailable(offersAvailableMap)
				setDiscountedItemsFromOffers(getDiscountedItemsFromItemsData(data.items, offersAvailableMap))
				setTotalSelectedOffersDiscount(
					calculateTotalDiscountFromSelectedOffers(data.items, offersAvailableMap)
				)
				setDiscountSummaryEntriesFromOffers(getAllDiscountSummaryEntries(data.items, offersAvailableMap))
			else
				mutedError("marketplace-sales/v1/cart-pricing did not return items in payload")
			end
		end)
			:catch(function(_)
				callback(localization.fetchFailed)
			end)
	end, {
		networking,
		itemsForOffersCartPricingRequest,
		signalState,
		flag2,
		callback,
		localization,
	})

	React.useEffect(function()
		if not flag then
			ref2.current = {}
			setState(nil)
			setOffersAvailable({})
			setDiscountedItemsFromOffers({})
			setTotalSelectedOffersDiscount(0)
			setDiscountSummaryEntriesFromOffers({})
		end
	end, { flag })

	local handleDeselectOfferId = React.useCallback(function(key)
		if ref.current then
			return
		end
		ref.current = true

		local clone = table.clone(v)

		if v[key] then
			v[key] = nil
		else
			v[key] = true
		end

		local result = postCartPricingForOffers(networking, {
			items = itemsForOffersCartPricingRequest,
			featureKey = "MARKETPLACE_CART",
			unselectedOffers = Cryo.Dictionary.keys(v),
		})

		result:andThen(function(data)
			if data and data.items then
				local offersAvailableMap = getOffersAvailableMap(data.availableOffers)
				setState(data.savingsSummary)
				setOffersAvailable(offersAvailableMap)
				setDiscountedItemsFromOffers(getDiscountedItemsFromItemsData(data.items, offersAvailableMap))
				setTotalSelectedOffersDiscount(
					calculateTotalDiscountFromSelectedOffers(data.items, offersAvailableMap)
				)
				setDiscountSummaryEntriesFromOffers(getAllDiscountSummaryEntries(data.items, offersAvailableMap))
			else
				mutedError("marketplace-sales/v1/cart-pricing did not return items in payload")
			end

			ref.current = false
		end)
			:catch(function(_)
				v = clone
				callback(localization.toggleFailed)

				ref.current = false
			end)
	end, { networking, itemsForOffersCartPricingRequest, callback, localization })

	return {
		offersAvailable = offersAvailable,
		discountedItemsFromOffers = discountedItemsFromOffers,
		totalSelectedOffersDiscount = totalSelectedOffersDiscount,
		discountSummaryEntriesFromOffers = discountSummaryEntriesFromOffers,
		savingsSummary = if state then decodeLuauUnicodeEscapes(state) else nil,
		handleDeselectOfferId = handleDeselectOfferId,
	}
end

return useOffersCartPricingCalculationsForCartItems