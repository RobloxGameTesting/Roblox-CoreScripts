local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")

local parent = AvatarExperienceRodux.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(state: boolean)
	return { state = state }
end)