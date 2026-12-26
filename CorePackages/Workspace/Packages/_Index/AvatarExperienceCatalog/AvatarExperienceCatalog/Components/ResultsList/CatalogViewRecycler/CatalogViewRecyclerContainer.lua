local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local RecycledFeed = require(parent.AvatarExperienceUIKit.RecycledFeed)

local useCatalogViewRecyclerViewModel = require(script.Parent.useCatalogViewRecyclerViewModel)

local function CatalogViewRecyclerContainer(p)
	local catalogViewRecyclerViewModel = useCatalogViewRecyclerViewModel(p)
	return React.createElement(RecycledFeed, catalogViewRecyclerViewModel)
end

return CatalogViewRecyclerContainer