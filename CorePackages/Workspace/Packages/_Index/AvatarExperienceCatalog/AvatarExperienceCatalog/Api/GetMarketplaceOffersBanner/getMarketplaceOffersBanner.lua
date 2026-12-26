local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local Http = require(parent.Http)
local Url = Http.Url
local LuauPolyfill = require(parent.LuauPolyfill)

local makeAXResponseHandler = require(AvatarExperienceCatalog.Utils.makeAXResponseHandler)
local normalizeMarketplaceOffersBannerResponse = require(script.Parent.normalizeMarketplaceOffersBannerResponse)
local MarketplaceOffersBannerTypes = require(script.Parent.MarketplaceOffersBannerTypes)
local constants = require(script.Parent.constants)

local function getMarketplaceOffersBanner(userId: string, callback, kind: string?)
	local featureKey
	if kind == "cart" then
		featureKey = constants.OFFERS_FOR_USER_FEATURE_KEY_CART
	else
		featureKey = constants.OFFERS_FOR_USER_FEATURE_KEY_FEED
	end
	local queryString = Url:makeQueryString({
		userId = userId,
		featureKey = featureKey,
	})
	local text = `{Url.APIS_URL}{constants.OFFERS_V1_RELATIVE_PATH}?{queryString}`
	local v, v2 = callback(text, "GET")
	local result = makeAXResponseHandler(v, normalizeMarketplaceOffersBannerResponse, {
		modelMismatchCounter = constants.FETCH_MARKETPLACE_OFFERS_BANNER_MODEL_MISMATCH_COUNTER_NAME,
		latencyCounter = constants.FETCH_MARKETPLACE_OFFERS_BANNER_LATENCY_COUNTER_NAME,
	})

	return result, v2
end

return { getMarketplaceOffersBanner = getMarketplaceOffersBanner }