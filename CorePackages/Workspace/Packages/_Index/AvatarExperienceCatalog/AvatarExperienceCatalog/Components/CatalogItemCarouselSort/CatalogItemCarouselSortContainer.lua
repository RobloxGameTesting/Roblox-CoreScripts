local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)

local CatalogItemCarouselSortView = require(script.Parent.CatalogItemCarouselSortView)
local useCatalogItemCarouselSortViewModel = require(script.Parent.useCatalogItemCarouselSortViewModel)

local function CatalogItemCarouselSortContainer(a, b)
	local catalogItemCarouselSortViewModel = useCatalogItemCarouselSortViewModel(a, b)
	return React.createElement(CatalogItemCarouselSortView, catalogItemCarouselSortViewModel)
end

return React.forwardRef(CatalogItemCarouselSortContainer)