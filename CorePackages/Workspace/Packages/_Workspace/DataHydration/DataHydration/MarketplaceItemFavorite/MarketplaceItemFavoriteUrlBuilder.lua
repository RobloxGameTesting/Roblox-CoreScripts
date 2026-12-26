local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local MarketplaceItemFavoriteStoreTypes = require(script.Parent.MarketplaceItemFavoriteStoreTypes)

local Url = Http.Url

local itemPaths = {
	Asset = "assets",
	Bundle = "bundles",
}

local dict = {
	Asset = "catalog/v1/favorites/users/assets/favorite",
	Bundle = "catalog/v1/favorites/users/bundles/favorite",
}

local function buildFavoriteUrl(userId: string, key, itemId: string)
	return UrlBuilder.new({
		base = Url.CATALOG_URL,
		path = "v1/favorites/users/{userId}/{itemPath}/{itemId}/favorite",
	})({
		userId = userId,
		itemPath = itemPaths[key],
		itemId = itemId,
	})
end

local function getEndpointName(key)
	return dict[key]
end

return {
	buildFavoriteUrl = buildFavoriteUrl,
	getEndpointName = getEndpointName,
}