local HttpService = game:GetService("HttpService")

local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local Http = require(parent.Http)
local Url = Http.Url
local LuauPolyfill = require(parent.LuauPolyfill)

local CatalogV2SearchItemDetails = require(AvatarExperienceCatalog.Models.CatalogV2SearchItemDetails)
local makeAXResponseHandler = require(AvatarExperienceCatalog.Utils.makeAXResponseHandler)
local normalizeCatalogV2SearchItemDetails = require(script.Parent.normalizeCatalogV2SearchItemDetails)
local constants = require(script.Parent.constants)
local FFlagAXCatalogSpecialFeaturesFilter = require(parent.AvatarExperienceFlags).FFlagAXCatalogSpecialFeaturesFilter

local state = { assetTypeIds = true, bundleTypeIds = true }
if FFlagAXCatalogSpecialFeaturesFilter then
	state.requiredPropertyFilters = true
end

local function buildQueryStringWithArrayParams(items): string
	local texts = {}

	for k, item in items do
		if state[k] and type(item) == "table" then
			for _, v in item do
				table.insert(texts, `{k}={HttpService:UrlEncode(tostring(v))}`)
			end
		elseif not state[k] then
			table.insert(texts, `{k}={HttpService:UrlEncode(tostring(item))}`)
		end
	end

	return table.concat(texts, "&")
end

local function getCatalogV2SearchItemDetails(callback, items)
	local queryStringWithArrayParams = buildQueryStringWithArrayParams(items)
	local text = `{Url.CATALOG_URL}v2/search/items/details?{queryStringWithArrayParams}`

	local v, v2 = callback(text, "GET")

	local result = makeAXResponseHandler(v, normalizeCatalogV2SearchItemDetails, {
		modelMismatchCounter = constants.FETCH_CATALOG_V2_SEARCH_ITEM_DETAILS_MODEL_MISMATCH_COUNTER_NAME,
		latencyCounter = constants.FETCH_CATALOG_V2_SEARCH_ITEM_DETAILS_LATENCY_COUNTER_NAME,
	})

	return result, v2
end

return {
	getCatalogV2SearchItemDetails = getCatalogV2SearchItemDetails,
	buildQueryStringWithArrayParams = buildQueryStringWithArrayParams,
}