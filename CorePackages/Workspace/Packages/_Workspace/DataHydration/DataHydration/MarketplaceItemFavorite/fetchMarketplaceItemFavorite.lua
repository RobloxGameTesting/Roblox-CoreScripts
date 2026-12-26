local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpRequest = require(parent.HttpRequest)
local Promise = require(parent.Promise)
local getLocalPlayerUserId = require(DataHydration.DataHydrationUtils).getLocalPlayerUserId

local MarketplaceItemFavoriteStoreTypes = require(script.Parent.MarketplaceItemFavoriteStoreTypes)
local MarketplaceItemFavoriteUrlBuilder = require(script.Parent.MarketplaceItemFavoriteUrlBuilder)

local function fetchMarketplaceItemFavorite(p, p2: string)
	local localPlayerUserId = getLocalPlayerUserId()
	if not localPlayerUserId then
		return Promise.reject({
			ClientError = "Missing or invalid local player ID",
			message = "Cannot fetch favorite status: missing or invalid local player ID",
		})
	end

	local favoriteUrl = MarketplaceItemFavoriteUrlBuilder.buildFavoriteUrl(tostring(localPlayerUserId), p, p2)

	local config = HttpRequest.config({
		requestFunction = function(p: string, p3: string, p4)
			return HttpRequest.requestFunctions.HttpRbxApi(p, p3, p4)
		end,
	})

	return config(favoriteUrl, "GET")
end

return fetchMarketplaceItemFavorite