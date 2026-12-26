local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")
local parent = AvatarExperienceRodux.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(currentCharacter)
	return { currentCharacter = currentCharacter }
end)