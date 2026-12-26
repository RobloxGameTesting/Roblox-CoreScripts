local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")
local parent = AvatarExperienceRodux.Parent
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator("SetItemDetailsPeekViewState", function(viewState)
	return { viewState = viewState }
end)