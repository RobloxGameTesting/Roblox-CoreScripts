local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local AvatarExperienceRodux = require(parent.AvatarExperienceRodux)

local function selectHydratedWidgetData(p)
	return p
		and p.AvatarExperience
		and p.AvatarExperience.Common
		and p.AvatarExperience.Common.Widgets
		and p.AvatarExperience.Common.Widgets.HydratedWidgetData
end

return selectHydratedWidgetData