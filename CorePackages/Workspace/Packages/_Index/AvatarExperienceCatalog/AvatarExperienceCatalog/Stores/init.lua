local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXCatalogOffersBannerEnabled = AvatarExperienceFlags.FFlagAXCatalogOffersBannerEnabled

local createAXShoppingCartStore = require(AvatarExperienceCatalog.Stores.createAXShoppingCartStore)
local createCatalogOffersBannerStore = require(AvatarExperienceCatalog.Stores.createCatalogOffersBannerStore)

local function getCatalogStores()
	return {
		shoppingCartStore = createAXShoppingCartStore(),
		catalogOffersBannerStore = if FFlagAXCatalogOffersBannerEnabled then createCatalogOffersBannerStore() else nil,
	}
end

return getCatalogStores