local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpService = game:GetService("HttpService")
local HttpRequest = require(parent.HttpRequest)
local Promise = require(parent.Promise)
local getLocalPlayerUserId = require(DataHydration.DataHydrationUtils).getLocalPlayerUserId

local MarketplaceItemFavoriteStoreTypes = require(script.Parent.MarketplaceItemFavoriteStoreTypes)
local MarketplaceItemFavoriteUrlBuilder = require(script.Parent.MarketplaceItemFavoriteUrlBuilder)

local function requestMarketplaceItemFavoriteUpdate(p, p2: string, flag: boolean)
	local localPlayerUserId = getLocalPlayerUserId()
	if not localPlayerUserId then
		return Promise.reject({
			ClientError = "Missing or invalid local player ID",
			message = "Cannot update favorite status: missing or invalid local player ID",
		})
	end

	local favoriteUrl = MarketplaceItemFavoriteUrlBuilder.buildFavoriteUrl(tostring(localPlayerUserId), p, p2)

	local config = HttpRequest.config({
		requestFunction = function(p: string, p3: string, p4)
			return HttpRequest.requestFunctions.RequestInternal(p, p3, p4)
		end,
	})

	local text = flag and "POST" or "DELETE"
	return config(favoriteUrl, text, {
		postBody = if flag then HttpService:JSONEncode({}) else nil,
	})
end

return requestMarketplaceItemFavoriteUpdate