local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local React = require(parent.React)

local CatalogPageMonolithDependenciesContext = require(script.Parent.CatalogPageMonolithDependenciesContext)

local function useCatalogPageMonolithDependencies()
	local catalogPageMonolithDependencies = React.useContext(CatalogPageMonolithDependenciesContext)
	assert(
		catalogPageMonolithDependencies,
		"useCatalogPageMonolithDependencies must be used within a CatalogPageMonolithDependenciesContext.Provider"
	)

	return catalogPageMonolithDependencies
end

return useCatalogPageMonolithDependencies