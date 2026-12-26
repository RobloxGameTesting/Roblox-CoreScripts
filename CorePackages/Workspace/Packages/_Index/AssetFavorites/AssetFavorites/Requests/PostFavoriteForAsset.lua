local AssetFavorites = script:FindFirstAncestor("AssetFavorites")
local HttpService = game:GetService("HttpService")
local parent = AssetFavorites.Parent
local Url = require(parent.Http).Url

local function PostFavoriteForAsset(callback, p: string, p2: string)
	local text = string.format("%s/v1/favorites/users/%s/assets/%s/favorite", Url.CATALOG_URL, p, p2)

	return callback(text, "POST", { postBody = HttpService:JSONEncode({}) })
end

return PostFavoriteForAsset