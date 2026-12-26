local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local normalize = AvatarExperienceCommon.Utils.normalize
local normalizeNotEmptyString = normalize.normalizeNotEmptyString
local makeNormalizeTableFn = normalize.makeNormalizeTableFn
local makeRequired = normalize.makeRequired

local MarketplaceOffersBannerTypes = require(script.Parent.MarketplaceOffersBannerTypes)
local decodeLuauUnicodeEscapes = require(script.Parent.decodeLuauUnicodeEscapes)

local FFlagAXUpdateOffersEndsUIWithBadge = AvatarExperienceFlags.FFlagAXUpdateOffersEndsUIWithBadge

local function normalizeDisplayString(localizedText) -- 1 equivalent call inferred from this helper
	local notEmptyString, v = normalizeNotEmptyString(localizedText)
	if notEmptyString == nil then
		return nil, v
	end
	return decodeLuauUnicodeEscapes(notEmptyString), nil
end

local normalizeTableFn = makeNormalizeTableFn({
	modalTitle = makeRequired(normalizeDisplayString),
	offerBodyLinkText = makeRequired(normalizeDisplayString),
	modalHeroIcon = normalizeNotEmptyString,
	termsBody = normalizeDisplayString,
	termsModalTitle = normalizeDisplayString,
})

local function normalizeModalForOfferRow(offer) -- 1 equivalent call inferred from this helper
	local v
	if type(offer.modal) == "table" then
		v = offer.modal
	elseif normalizeNotEmptyString(offer.modalTitle) ~= nil then
		v = offer
	end
	if not v then
		return nil
	end

	local tableFn = normalizeTableFn(v)
	if not tableFn or not tableFn.modalTitle or not tableFn.offerBodyLinkText then
		return nil
	end
	return tableFn
end

local function normalizeOfferRow(offer)
	if type(offer) ~= "table" then
		return nil, `expected offer row to be a table, got {type(offer)}`
	end

	local notEmptyString = normalizeNotEmptyString(offer.icon)
	local displayString = normalizeDisplayString(offer.localizedText) -- inferred equivalent call
	local notEmptyString2 = normalizeNotEmptyString(offer.offerId)

	local notEmptyString3
	if FFlagAXUpdateOffersEndsUIWithBadge then
		notEmptyString3 = normalizeNotEmptyString(offer.expirationTimeInUTC)
	end

	if not notEmptyString and not displayString and not notEmptyString2 then
		return nil, "offer row has no recognized identity fields (icon, localizedText, offerId)"
	end

	local v = {}
	if notEmptyString then
		v.icon = notEmptyString
	end
	if displayString then
		v.localizedText = displayString
	end
	if notEmptyString2 then
		v.offerId = notEmptyString2
	end
	if FFlagAXUpdateOffersEndsUIWithBadge and notEmptyString3 then
		v.expirationTimeInUTC = notEmptyString3
	end
	v.modal = normalizeModalForOfferRow(offer) -- inferred equivalent call
	return v, nil
end

local function normalizeMarketplaceOffersBannerResponse(p)
	if p == nil then
		return nil, nil
	end

	if type(p) ~= "table" then
		return nil, `MarketplaceOffersBanner: expected response body to be a table, got {type(p)}`
	end

	local offers = p.offers
	if offers == nil then
		return nil, nil
	end

	if type(offers) ~= "table" then
		return nil, `MarketplaceOffersBanner: expected 'offers' field to be a table, got {type(offers)}`
	end

	if #offers == 0 then
		return nil, nil
	end

	local texts = {}
	local offers2 = {}
	for k, offer in offers do
		local offerRow, v = normalizeOfferRow(offer)
		if v then
			table.insert(texts, `offers[{k}]: {v}`)
		end
		if offerRow then
			table.insert(offers2, offerRow)
		end
	end

	local text
	if next(texts) then
		text = "MarketplaceOffersBanner: " .. table.concat(texts, "; ")
	end

	if #offers2 == 0 then
		return nil, text
	end

	return { offers = offers2 }, text
end

return normalizeMarketplaceOffersBannerResponse