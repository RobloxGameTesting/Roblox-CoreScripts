local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = require(parent.Http).Url
local Constants = require(AvatarExperienceCatalog.Sdui.Constants)

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = Constants.CatalogSduiUrl,
})

local function getCatalogPageUrl()
	return urlBuilder()
end
return getCatalogPageUrl