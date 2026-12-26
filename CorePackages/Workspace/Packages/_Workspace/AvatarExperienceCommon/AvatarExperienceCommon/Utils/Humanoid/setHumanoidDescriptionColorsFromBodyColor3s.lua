local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local BODY_PART_FOR_SKIN_COLORING_ID_TO_HUMANOID_DESCRIPTION = require(AvatarExperienceCommon.Constants).BODY_PART_FOR_SKIN_COLORING_ID_TO_HUMANOID_DESCRIPTION

local function setHumanoidDescriptionColorsFromBodyColor3s(humanoid, items)
	if items then
		for k, item in items do
			local key = BODY_PART_FOR_SKIN_COLORING_ID_TO_HUMANOID_DESCRIPTION[k]
			humanoid[key] = item
		end
	end
end

return setHumanoidDescriptionColorsFromBodyColor3s