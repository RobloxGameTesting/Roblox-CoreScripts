local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local Http = require(parent.Http)
local Url = Http.Url
local LuauPolyfill = require(parent.LuauPolyfill)

local makeAXResponseHandler = require(AvatarExperienceCatalog.Utils.makeAXResponseHandler)
local normalizeFaeStatus = require(script.Parent.normalizeFaeStatus)
local constants = require(script.Parent.constants)

local function getFaeStatus(callback)
	local queryString = Url:makeQueryString({
		featureNames = "ShowFaeUpsellInMarketplace,AllowFaeItemToBeClaimed",
		nameSpace = "avatar_marketplace_user_journey/MarketplaceUserJourney",
	})
	local v, v2 = callback(`{Url.APIS_URL}access-management/v1/feature-access?{queryString}`, "GET")

	local result = makeAXResponseHandler(v, normalizeFaeStatus, {
		modelMismatchCounter = constants.FETCH_FAE_STATUS_MODEL_MISMATCH_COUNTER_NAME,
		latencyCounter = constants.FETCH_FAE_STATUS_LATENCY_COUNTER_NAME,
	})

	return result, v2
end

return { getFaeStatus = getFaeStatus }