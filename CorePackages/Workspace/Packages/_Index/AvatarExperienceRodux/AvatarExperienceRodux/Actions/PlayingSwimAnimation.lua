local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")
local parent = AvatarExperienceRodux.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(playingSwimAnimation)
	return { playingSwimAnimation = playingSwimAnimation }
end)