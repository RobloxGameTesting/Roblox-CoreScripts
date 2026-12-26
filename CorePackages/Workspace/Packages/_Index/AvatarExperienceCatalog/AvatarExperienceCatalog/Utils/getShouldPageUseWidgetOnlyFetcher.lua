local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)

local CatalogCategories = AvatarExperienceModel.Enums.CatalogCategories

local id = CatalogCategories.Recommended:rawValue()

local function getShouldPageUseWidgetOnlyFetcher(p, p2: number?, p3: string?): boolean
	if not p then
		return false
	end

	if p3 then
		return false
	end

	if p.Id ~= id then
		return false
	end

	if p2 and p2 > 0 then
		return false
	end

	return true
end

return getShouldPageUseWidgetOnlyFetcher