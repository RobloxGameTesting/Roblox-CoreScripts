local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")
local parent = AvatarExperienceRodux.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator("SetLookDetailsPeekViewSelectedTab", function(selectedTab)
	return { selectedTab = selectedTab }
end)