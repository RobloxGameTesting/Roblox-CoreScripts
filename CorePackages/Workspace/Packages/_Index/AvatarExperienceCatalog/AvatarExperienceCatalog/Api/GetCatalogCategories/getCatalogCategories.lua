local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local Http = require(parent.Http)
local Url = Http.Url
local LuauPolyfill = require(parent.LuauPolyfill)

local makeAXResponseHandler = require(AvatarExperienceCatalog.Utils.makeAXResponseHandler)
local normalizeCatalogCategories = require(script.Parent.normalizeCatalogCategories)
local constants = require(script.Parent.constants)

local function getCatalogCategories(callback, versionId: number)
	local queryString = Url:makeQueryString({ versionId = versionId })
	local v, v2 = callback(`{Url.APIS_URL}marketplace-widgets/v1/pills?{queryString}`, "GET")

	local result = makeAXResponseHandler(v, normalizeCatalogCategories, {
		modelMismatchCounter = constants.FETCH_CATALOG_CATEGORIES_MODEL_MISMATCH_COUNTER_NAME,
		latencyCounter = constants.FETCH_CATALOG_CATEGORIES_LATENCY_COUNTER_NAME,
	})

	return result, v2
end

return { getCatalogCategories = getCatalogCategories }