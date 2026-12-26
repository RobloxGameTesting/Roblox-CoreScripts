local MarketplaceOffersBannerTypes = require(script.Parent.MarketplaceOffersBannerTypes)

local function getMarketplaceOffersBannerOfferDisplayTitle(offer) -- 1 equivalent call inferred from this helper
	return offer.localizedText
end

local function getMarketplaceOffersBannerOfferDisplayId(p)
	return p.offerId
end

local function marketplaceOffersBannerPayloadHasRenderableOffer(p): boolean
	for _, offer in p.offers do
		if getMarketplaceOffersBannerOfferDisplayTitle(offer) ~= nil then -- inferred equivalent call
			return true
		end
	end
	return false
end

return {
	getMarketplaceOffersBannerOfferDisplayTitle = getMarketplaceOffersBannerOfferDisplayTitle,
	getMarketplaceOffersBannerOfferDisplayId = getMarketplaceOffersBannerOfferDisplayId,
	marketplaceOffersBannerPayloadHasRenderableOffer = marketplaceOffersBannerPayloadHasRenderableOffer,
}