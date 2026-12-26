local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local CatalogSubcategories = require(AvatarExperienceCommon.Enums.CatalogSubcategories)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local CatalogCategories = AvatarExperienceModel.Enums.CatalogCategories

local CategoryTypes = require(script.Parent.CategoryTypes)

return {}