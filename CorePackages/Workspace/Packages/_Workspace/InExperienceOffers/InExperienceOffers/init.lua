local getAllUserOffers = require(script.Api.getAllUserOffers)
local GetOffersStore = require(script.Stores.GetOffersStore)
local createOffersStore = require(script.Stores.GetOffersStore.createOffersStore)
local createOfferBadgeTextSignal = require(script.Utils.createOfferBadgeTextSignal)
local getOfferBadgeText = require(script.Utils.getOfferBadgeText)
local getOffersForKey = require(script.Utils.getOffersForKey)
local getRemainingTimeText = require(script.Utils.getRemainingTimeText)
local hasOfferForAnyKey = require(script.Utils.hasOfferForAnyKey)
local isNotificationEligible = require(script.Utils.isNotificationEligible)
local selectActiveOffer = require(script.Utils.selectActiveOffer)
local useOfferBadgeText = require(script.Hooks.useOfferBadgeText)
local useOffersForKey = require(script.Hooks.useOffersForKey)
local useRemainingTimeText = require(script.Hooks.useRemainingTimeText)
local useShopHasItems = require(script.Hooks.useShopHasItems)
local Types = require(script.Types)

local FeatureKey = require(script.Enums.FeatureKey)
local NotificationLocation = require(script.Enums.NotificationLocation)
local OfferStatus = require(script.Enums.OfferStatus)

return {
	getAllUserOffers = getAllUserOffers,
	getOffersStore = GetOffersStore,
	FeatureKeys = FeatureKey,
	NotificationLocation = NotificationLocation,
	OfferStatuses = OfferStatus,
	Hooks = {
		useOfferBadgeText = useOfferBadgeText,
		useOffersForKey = useOffersForKey,
		useRemainingTimeText = useRemainingTimeText,
		useShopHasItems = useShopHasItems,
	},
	Utils = {
		createOfferBadgeTextSignal = createOfferBadgeTextSignal,
		getOfferBadgeText = getOfferBadgeText,
		getOffersForKey = getOffersForKey,
		getRemainingTimeText = getRemainingTimeText,
		hasOfferForAnyKey = hasOfferForAnyKey,
		isNotificationEligible = isNotificationEligible,
		selectActiveOffer = selectActiveOffer,
	},

	["jest.config"] = script["jest.config"],
}