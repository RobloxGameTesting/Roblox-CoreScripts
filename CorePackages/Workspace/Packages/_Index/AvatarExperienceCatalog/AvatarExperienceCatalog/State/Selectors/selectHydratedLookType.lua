local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum

local selectHydratedWidgetData = require(script.Parent.selectHydratedWidgetData)

local function selectHydratedLookType(p, key: string)
	local hydratedWidgetData = selectHydratedWidgetData(p)
	local v = hydratedWidgetData and hydratedWidgetData[ItemTypeEnum.Look]
	local v2 = v and v[key]
	return v2 and v2.lookType or nil
end

return selectHydratedLookType