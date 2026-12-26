local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local normalize = AvatarExperienceCommon.Utils.normalize
local normalizeBoolean = normalize.normalizeBoolean
local normalizeNumber = normalize.normalizeNumber
local normalizeNotEmptyString = normalize.normalizeNotEmptyString
local makeNormalizeTableFn = normalize.makeNormalizeTableFn
local makeNormalizeListFn = normalize.makeNormalizeListFn
local makeRequired = normalize.makeRequired

local CartPricingForOffersTypes = require(script.Parent.CartPricingForOffersTypes)

local FFlagAXUpdateOffersEndsUIWithBadge = AvatarExperienceFlags.FFlagAXUpdateOffersEndsUIWithBadge

local normalizeTableFn = makeNormalizeTableFn({
	discountCampaign = { fn = normalizeNotEmptyString },
	localizedDiscountAttribution = { fn = normalizeNotEmptyString },
	robuxDiscountAmount = { fn = normalizeNumber },
	robuxDiscountPercentage = { fn = normalizeNumber },
})

local normalizeTableFn2 = makeNormalizeTableFn({
	discounts = { fn = makeNormalizeListFn(normalizeTableFn) },
	originalPrice = { fn = normalizeNumber },
	totalDiscountAmount = { fn = normalizeNumber },
	totalDiscountPercentage = { fn = normalizeNumber },
})

local normalizeTableFn3 = makeNormalizeTableFn({
	collectibleItemId = makeRequired(normalizeNotEmptyString),
	discountInformation = { fn = normalizeTableFn2 },
	priceInRobux = { fn = normalizeNumber },
	regularPriceInRobux = { fn = normalizeNumber },
})

local normalizeTableFn4 = if FFlagAXUpdateOffersEndsUIWithBadge
	then makeNormalizeTableFn({
		expirationTimeUtc = { fn = normalizeNotEmptyString },
		localizedDescription = { fn = normalizeNotEmptyString },
		offerId = makeRequired(normalizeNotEmptyString),
		selected = { fn = normalizeBoolean },
	})
	else makeNormalizeTableFn({
		localizedDescription = { fn = normalizeNotEmptyString },
		offerId = makeRequired(normalizeNotEmptyString),
		selected = { fn = normalizeBoolean },
	})

local function normalizeCartPricingForOffersResponse(data)
	if data == nil then
		return nil, nil
	end

	if type(data) ~= "table" then
		return nil, "CartPricingForOffers: unexpected response body type"
	end

	local v = { items = {} }
	local texts = {}

	if data.items ~= nil then
		local listFn, v2 = makeNormalizeListFn(normalizeTableFn3)(data.items)
		if v2 then
			table.insert(texts, `items normalization failed with: {v2}`)
		end
		v.items = listFn
	end

	if data.availableOffers ~= nil then
		local listFn, v2 = makeNormalizeListFn(normalizeTableFn4)(data.availableOffers)
		if v2 then
			table.insert(texts, `availableOffers normalization failed with: {v2}`)
		end
		v.availableOffers = listFn
	end

	v.savingsSummary = normalizeNotEmptyString(data.savingsSummary)

	local text = if next(texts) then table.concat(texts, " ") else nil
	return v, text
end

return normalizeCartPricingForOffersResponse