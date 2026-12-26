local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local Constants = require(AvatarExperienceCatalog.Sdui.Constants)

local dict = { ["catalog-tab:all"] = "catalog-tab:recommended" }

local function getCatalogPageIdentifier(key: string): string
	local v = dict[key] or key
	return `{Constants.CatalogContentIdentifierPrefix}:{v}`
end

return getCatalogPageIdentifier