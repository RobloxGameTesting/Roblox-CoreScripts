local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local AXCatalogStoreContext = require(AvatarExperienceCatalog.Context.AXCatalogStoreContext)

local Stores = require(AvatarExperienceCatalog.Stores)

local function useAXCatalogStoreContext()
	local axCatalogStore = React.useContext(AXCatalogStoreContext)
	if not axCatalogStore then
		warn("useAXCatalogStoreContext must be used within an AXCatalogStoreContext provider")
		return Stores()
	end
	return axCatalogStore
end

return useAXCatalogStoreContext