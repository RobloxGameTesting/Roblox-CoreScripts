local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")

local parent = AvatarExperienceRodux.Parent
local Rodux = require(parent.Rodux)

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)

return Rodux.makeActionCreator(script.Name, function(colors, bodyPartColorRangeIds)
	return {
		colors = colors,
		bodyPartColorRangeIds = bodyPartColorRangeIds,
	}
end)